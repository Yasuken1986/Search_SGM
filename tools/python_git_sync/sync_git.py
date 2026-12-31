#!/usr/bin/env python3
"""Sincronización segura de ramas entre remotos Git, sin dependencias externas.

La herramienta usa Git nativo para transportar objetos e historial. Python solo
orquesta la lectura en un repositorio temporal y la publicación explícita.
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from dataclasses import dataclass, field
from pathlib import Path
from typing import Dict, List, Optional, Sequence, Tuple


class SyncError(Exception):
    """Error que debe mostrarse sin una traza técnica innecesaria."""


@dataclass
class Plan:
    source_branch: str
    destination_branch: str
    source_sha: str
    destination_sha: Optional[str]
    destination_empty: bool
    action: str
    detail: str
    tag_refspecs: List[str] = field(default_factory=list)
    tag_conflicts: List[str] = field(default_factory=list)


def redact(text: str, urls: Sequence[str] = ()) -> str:
    """Evita mostrar URLs con credenciales o secretos en los errores."""
    for url in urls:
        if url:
            text = text.replace(url, "<repositorio>")
    text = re.sub(
        r"(?P<scheme>\b[a-zA-Z][a-zA-Z0-9+.-]*://)[^/\s@]+@",
        r"\g<scheme><credenciales>@",
        text,
    )
    text = re.sub(
        r"(?i)(token|password|passwd|secret)([=:])[^\s&]+",
        r"\1\2<oculto>",
        text,
    )
    return text.strip()


def git_command(
    args: Sequence[str],
    *,
    cwd: Optional[Path] = None,
    urls: Sequence[str] = (),
    check: bool = True,
) -> subprocess.CompletedProcess:
    """Ejecuta Git sin shell, sin stdin interactivo y sin cambiar el PWD."""
    env = os.environ.copy()
    env["GIT_TERMINAL_PROMPT"] = "0"
    env["LC_ALL"] = "C"
    try:
        result = subprocess.run(
            ["git", *args],
            cwd=str(cwd) if cwd is not None else None,
            env=env,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )
    except FileNotFoundError as exc:
        raise SyncError("No se encontró el comando git. Instálalo en Termux.") from exc
    except OSError as exc:
        raise SyncError(f"No se pudo ejecutar Git: {redact(str(exc), urls)}") from exc
    if check and result.returncode != 0:
        detail = redact(result.stderr or result.stdout, urls)
        suffix = f": {detail}" if detail else ""
        raise SyncError(f"Git terminó con código {result.returncode}{suffix}")
    return result


def validate_branch(branch: str) -> None:
    if not branch or branch.startswith("-"):
        raise SyncError("El nombre de la rama no es válido.")
    result = git_command(
        ["check-ref-format", f"refs/heads/{branch}"], check=False
    )
    if result.returncode != 0:
        raise SyncError(f"El nombre de rama no es válido: {branch}")


def remote_refs(url: str, urls: Sequence[str]) -> Dict[str, str]:
    """Lee referencias remotas; no imprime la URL ni sus credenciales."""
    result = git_command(["ls-remote", "--", url], urls=urls, check=False)
    if result.returncode != 0:
        detail = redact(result.stderr or result.stdout, urls)
        suffix = f": {detail}" if detail else ""
        raise SyncError(
            "No se pudo consultar el repositorio destino; comprueba la URL, "
            f"la conectividad y la autenticación (código {result.returncode}){suffix}"
        )
    refs: Dict[str, str] = {}
    for line in result.stdout.splitlines():
        fields = line.split("\t", 1)
        if len(fields) != 2:
            continue
        sha, ref = fields
        if ref.startswith("refs/") and re.fullmatch(r"[0-9a-fA-F]{40}|[0-9a-fA-F]{64}", sha):
            refs[ref] = sha.lower()
    return refs


def refs_under(mirror: Path, namespace: str) -> Dict[str, str]:
    result = git_command(
        ["for-each-ref", "--format=%(refname) %(objectname)", namespace],
        cwd=mirror,
    )
    refs: Dict[str, str] = {}
    for line in result.stdout.splitlines():
        fields = line.split()
        if len(fields) == 2:
            refs[fields[0]] = fields[1].lower()
    return refs


def tag_changes(
    mirror: Path, destination_refs: Dict[str, str], include_tags: bool
) -> Tuple[List[str], List[str]]:
    refspecs: List[str] = []
    conflicts: List[str] = []
    if include_tags:
        for ref, sha in sorted(refs_under(mirror, "refs/tags").items()):
            if ref in destination_refs and destination_refs[ref] != sha:
                conflicts.append(ref)
            elif ref not in destination_refs:
                refspecs.append(f"{ref}:{ref}")
    return refspecs, conflicts


def is_ancestor(ancestor: str, descendant: str, mirror: Path, urls: Sequence[str]) -> bool:
    result = git_command(
        ["merge-base", "--is-ancestor", ancestor, descendant],
        cwd=mirror,
        urls=urls,
        check=False,
    )
    if result.returncode == 0:
        return True
    if result.returncode == 1:
        return False
    detail = redact(result.stderr or result.stdout, urls)
    suffix = f": {detail}" if detail else ""
    raise SyncError(f"No se pudo comparar el historial Git{suffix}")


def common_ancestor(source: str, destination: str, mirror: Path, urls: Sequence[str]) -> Optional[str]:
    result = git_command(
        ["merge-base", source, destination],
        cwd=mirror,
        urls=urls,
        check=False,
    )
    if result.returncode == 0:
        return result.stdout.strip().splitlines()[0]
    if result.returncode == 1:
        return None
    detail = redact(result.stderr or result.stdout, urls)
    suffix = f": {detail}" if detail else ""
    raise SyncError(f"No se pudo buscar el ancestro común{suffix}")


def make_plan(
    mirror: Path,
    source_url: str,
    destination_url: str,
    source_branch: str,
    destination_branch: str,
    include_tags: bool,
    destination_refs: Optional[Dict[str, str]] = None,
    temporary_destination_ref: str = "refs/sgm/destination",
) -> Plan:
    urls = (source_url, destination_url)
    source_ref = f"refs/heads/{source_branch}"
    destination_ref = f"refs/heads/{destination_branch}"

    result = git_command(
        ["show-ref", "--verify", "--quiet", source_ref], cwd=mirror, check=False
    )
    if result.returncode != 0:
        raise SyncError(f"La rama de origen {source_branch} no existe en el repositorio leído.")
    source_sha = git_command(["rev-parse", source_ref], cwd=mirror).stdout.strip()

    if destination_refs is None:
        destination_refs = remote_refs(destination_url, urls)
    destination_sha = destination_refs.get(destination_ref)
    destination_empty = not any(ref.startswith("refs/heads/") for ref in destination_refs)

    if destination_sha is not None:
        result = git_command(
            [
                "fetch",
                "--no-tags",
                "--",
                destination_url,
                f"{destination_ref}:{temporary_destination_ref}",
            ],
            cwd=mirror,
            urls=urls,
            check=False,
        )
        if result.returncode != 0:
            detail = redact(result.stderr or result.stdout, urls)
            suffix = f": {detail}" if detail else ""
            raise SyncError(
                "No se pudo leer la rama de destino; no se publicó nada"
                f" (código {result.returncode}){suffix}"
            )

    if destination_sha is None:
        action = "create"
        if destination_empty:
            detail = "El repositorio destino no tiene ramas; se creará la rama destino."
        else:
            detail = "La rama destino no existe; se creará sin tocar las demás ramas."
    elif destination_sha == source_sha:
        action = "up-to-date"
        detail = "El origen y el destino ya tienen el mismo commit; no hay que publicar."
    elif is_ancestor(destination_sha, source_sha, mirror, urls):
        action = "fast-forward"
        detail = "El destino es un ancestro del origen; el push será de avance rápido."
    elif is_ancestor(source_sha, destination_sha, mirror, urls):
        action = "destination-ahead"
        detail = "El destino contiene commits que no están en el origen; se rechaza para no perderlos."
    elif common_ancestor(source_sha, destination_sha, mirror, urls) is not None:
        action = "diverged"
        detail = "Los historiales divergieron; no se hará merge automático ni push forzado."
    else:
        action = "unrelated"
        detail = (
            "El destino tiene un historial independiente. No se publicará: elige una rama "
            "destino nueva o integra manualmente ambos historiales en una copia revisada."
        )

    tag_refspecs, tag_conflicts = tag_changes(mirror, destination_refs, include_tags)

    return Plan(
        source_branch=source_branch,
        destination_branch=destination_branch,
        source_sha=source_sha,
        destination_sha=destination_sha,
        destination_empty=destination_empty,
        action=action,
        detail=detail,
        tag_refspecs=tag_refspecs,
        tag_conflicts=tag_conflicts,
    )


def print_plan(plan: Plan, dry_run: bool) -> None:
    destination = plan.destination_sha or "(inexistente)"
    print(f"[INFO] Rama origen: {plan.source_branch} ({plan.source_sha})")
    print(f"[INFO] Rama destino: {plan.destination_branch} ({destination})")
    print(f"[INFO] {plan.detail}")
    if plan.tag_conflicts:
        print(f"[ERROR] Etiquetas con valores diferentes: {', '.join(plan.tag_conflicts)}")
    if dry_run:
        print("[INFO] Simulación: no se modificará ningún repositorio remoto.")


def confirm_publication(plan: Plan) -> bool:
    try:
        answer = input(
            f"¿Confirmas publicar {plan.source_branch} como {plan.destination_branch}? [s/N] "
        ).strip().lower()
    except EOFError:
        print("\n[CANCELADO] No se publicó nada.", file=sys.stderr)
        return False
    return answer in {"s", "si", "sí", "y", "yes"}


def publish(
    mirror: Path,
    destination_url: str,
    plan: Plan,
    urls: Sequence[str],
) -> None:
    source_ref = f"refs/heads/{plan.source_branch}"
    destination_ref = f"refs/heads/{plan.destination_branch}"
    refspecs = [f"{source_ref}:{destination_ref}", *plan.tag_refspecs]
    command = ["push", "--no-follow-tags"]
    if plan.tag_refspecs:
        # Evita una publicación parcial si el servidor admite atomic push.
        command.append("--atomic")
    command.extend(["--", destination_url, *refspecs])
    result = git_command(command, cwd=mirror, urls=urls, check=False)
    if result.returncode != 0:
        detail = redact(result.stderr or result.stdout, urls)
        suffix = f": {detail}" if detail else ""
        raise SyncError(
            "Git rechazó la publicación; no se usó fuerza ni se borraron referencias"
            f" (código {result.returncode}){suffix}"
        )
    print(f"[OK] Rama {plan.destination_branch} publicada con SHA {plan.source_sha}.")
    if plan.tag_refspecs:
        print(f"[OK] Se crearon {len(plan.tag_refspecs)} etiqueta(s) nueva(s).")


def execute_all(args: argparse.Namespace, mirror: Path, urls: Sequence[str]) -> int:
    """Transfiere todas las ramas con el mismo nombre, sin borrar las destino."""
    source_refs = refs_under(mirror, "refs/heads")
    if not source_refs:
        raise SyncError("El repositorio de origen no tiene ramas que transferir.")
    destination_refs = remote_refs(args.destination, urls)
    plans: List[Plan] = []
    for index, source_ref in enumerate(sorted(source_refs)):
        branch = source_ref[len("refs/heads/") :]
        plans.append(
            make_plan(
                mirror,
                args.source,
                args.destination,
                branch,
                branch,
                False,
                destination_refs=destination_refs,
                temporary_destination_ref=f"refs/sgm/destination/{index}",
            )
        )
    tag_refspecs, tag_conflicts = tag_changes(
        mirror, destination_refs, args.include_tags
    )
    for plan in plans:
        print_plan(plan, False)
    if args.dry_run:
        print("[INFO] Simulación: no se modificará ningún repositorio remoto.")
    if tag_conflicts:
        print(f"[ERROR] Etiquetas con valores diferentes: {', '.join(tag_conflicts)}")
        print("[ERROR] No se publicará nada porque alguna etiqueta ya existe con otro valor.", file=sys.stderr)
        return 1
    unsafe = [plan for plan in plans if plan.action in {"destination-ahead", "diverged", "unrelated"}]
    if unsafe:
        print(
            "[ERROR] Una o más ramas tienen historiales incompatibles; no se publicó nada.",
            file=sys.stderr,
        )
        return 1

    changes = [plan for plan in plans if plan.action != "up-to-date"]
    if not changes and not tag_refspecs:
        print("[OK] Todas las ramas ya están sincronizadas; no hay que publicar.")
        return 0
    if args.dry_run:
        print("[OK] Simulación completada; no se publicó nada.")
        return 0
    if not args.yes:
        try:
            answer = input(
                f"¿Confirmas publicar {len(changes)} rama(s) con el mismo nombre? [s/N] "
            ).strip().lower()
        except EOFError:
            answer = ""
        if answer not in {"s", "si", "sí", "y", "yes"}:
            print("[CANCELADO] No se publicó nada.", file=sys.stderr)
            return 1

    refspecs = [
        f"refs/heads/{plan.source_branch}:refs/heads/{plan.destination_branch}"
        for plan in changes
    ]
    refspecs.extend(tag_refspecs)
    result = git_command(
        ["push", "--atomic", "--no-follow-tags", "--", args.destination, *refspecs],
        cwd=mirror,
        urls=urls,
        check=False,
    )
    if result.returncode != 0:
        detail = redact(result.stderr or result.stdout, urls)
        suffix = f": {detail}" if detail else ""
        raise SyncError(
            "Git rechazó la publicación completa; no se usó fuerza ni se borraron referencias"
            f" (código {result.returncode}){suffix}"
        )
    print(f"[OK] Publicación completa: {len(changes)} rama(s) actualizada(s).")
    if tag_refspecs:
        print(f"[OK] Se crearon {len(tag_refspecs)} etiqueta(s) nueva(s).")
    return 0


def execute(args: argparse.Namespace) -> int:
    if args.all_branches:
        if args.source_branch or args.destination_branch:
            raise SyncError("--all-branches no se puede combinar con ramas individuales.")
    else:
        if not args.source_branch or not args.destination_branch:
            raise SyncError("Indica ambas ramas o utiliza --all-branches.")
        validate_branch(args.source_branch)
        validate_branch(args.destination_branch)
    if shutil.which("git") is None:
        raise SyncError("No se encontró Git. Instálalo con 'pkg install git' en Termux.")

    urls = (args.source, args.destination)
    temporary_root = Path(tempfile.mkdtemp(prefix="sgm-git-sync-"))
    mirror = temporary_root / "mirror.git"
    try:
        result = git_command(
            ["clone", "--mirror", "--", args.source, str(mirror)],
            urls=urls,
            check=False,
        )
        if result.returncode != 0:
            detail = redact(result.stderr or result.stdout, urls)
            suffix = f": {detail}" if detail else ""
            raise SyncError(
                "No se pudo leer el repositorio de origen; comprueba la URL, "
                f"la conectividad y la autenticación (código {result.returncode}){suffix}"
            )

        if args.all_branches:
            return execute_all(args, mirror, urls)

        plan = make_plan(
            mirror,
            args.source,
            args.destination,
            args.source_branch,
            args.destination_branch,
            args.include_tags,
        )
        print_plan(plan, args.dry_run)

        if plan.tag_conflicts:
            print(
                "[ERROR] No se publicará nada porque alguna etiqueta ya existe con otro valor.",
                file=sys.stderr,
            )
            return 1
        if plan.action in {"destination-ahead", "diverged", "unrelated"}:
            print("[ERROR] Operación rechazada por seguridad; no se publicó nada.", file=sys.stderr)
            return 1
        if plan.action == "up-to-date":
            print("[OK] No fue necesaria ninguna publicación.")
            return 0
        if args.dry_run:
            print("[OK] Simulación completada; no se publicó nada.")
            return 0
        if not args.yes and not confirm_publication(plan):
            print("[CANCELADO] No se publicó nada.", file=sys.stderr)
            return 1

        publish(mirror, args.destination, plan, urls)
        return 0
    finally:
        try:
            shutil.rmtree(temporary_root)
        except OSError as exc:
            print(
                f"[WARN] No se pudo eliminar el directorio temporal {temporary_root}: {exc}",
                file=sys.stderr,
            )


def add_common_arguments(parser: argparse.ArgumentParser) -> None:
    parser.add_argument("--source", required=True, help="URL o ruta del repositorio de origen")
    parser.add_argument("--source-branch", help="Rama que se leerá (requerida salvo --all-branches)")
    parser.add_argument("--destination", required=True, help="URL o ruta del repositorio destino")
    parser.add_argument(
        "--destination-branch", help="Rama destino (requerida salvo --all-branches)"
    )
    parser.add_argument(
        "--all-branches",
        action="store_true",
        help="Transfiere todas las ramas con el mismo nombre; nunca borra ramas del destino",
    )
    parser.add_argument(
        "--dry-run", action="store_true", help="Detecta y muestra el plan sin publicar"
    )
    parser.add_argument(
        "--yes",
        action="store_true",
        help="Omite la confirmación; úsalo solo con autorización explícita",
    )
    parser.add_argument(
        "--include-tags",
        action="store_true",
        help="Incluye etiquetas nuevas; rechaza etiquetas existentes diferentes",
    )


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        description="Sincroniza ramas Git sin pull, merge automático ni push forzado."
    )
    subparsers = parser.add_subparsers(dest="operation")
    for name, help_text in (
        ("gitlab-to-github", "GitLab → GitHub"),
        ("github-to-gitlab", "GitHub → GitLab"),
        ("sync", "Operación personalizada entre dos remotos Git"),
    ):
        subparser = subparsers.add_parser(name, help=help_text)
        add_common_arguments(subparser)
    return parser


def ask_yes_no(question: str) -> bool:
    try:
        answer = input(f"{question} [s/N] ").strip().lower()
    except EOFError:
        return False
    return answer in {"s", "si", "sí", "y", "yes"}


def interactive_args() -> Optional[argparse.Namespace]:
    print("SINCRONIZADOR GIT — GitLab ↔ GitHub")
    print("1) GitLab → GitHub")
    print("2) GitHub → GitLab")
    print("3) Operación personalizada")
    print("4) Salir")
    choice = input("Elige una opción: ").strip()
    if choice == "4":
        print("[OK] Salió.")
        return None
    if choice not in {"1", "2", "3"}:
        raise SyncError("Opción no válida.")
    operation = {"1": "gitlab-to-github", "2": "github-to-gitlab", "3": "sync"}[choice]
    try:
        source = input("Repositorio de origen (URL o ruta): ").strip()
        destination = input("Repositorio destino (URL o ruta): ").strip()
        all_branches = ask_yes_no(
            "¿Quieres transferir todas las ramas conservando sus nombres?"
        )
        if all_branches:
            source_branch = ""
            destination_branch = ""
        else:
            source_branch = input("Rama de origen: ").strip()
            destination_branch = input("Rama de destino: ").strip()
    except EOFError as exc:
        raise SyncError("Operación cancelada.") from exc
    if not all((source, destination)) or (
        not all_branches and not all((source_branch, destination_branch))
    ):
        raise SyncError("Debes indicar origen, destino y las ramas seleccionadas.")
    return argparse.Namespace(
        operation=operation,
        source=source,
        source_branch=source_branch,
        destination=destination,
        destination_branch=destination_branch,
        all_branches=all_branches,
        dry_run=ask_yes_no("¿Quieres ejecutar una simulación?"),
        yes=False,
        include_tags=ask_yes_no("¿Quieres incluir etiquetas nuevas?"),
    )


def main(argv: Optional[Sequence[str]] = None) -> int:
    arguments = list(sys.argv[1:] if argv is None else argv)
    try:
        if not arguments:
            args = interactive_args()
            if args is None:
                return 0
        else:
            args = build_parser().parse_args(arguments)
            if not hasattr(args, "source"):
                build_parser().print_help()
                return 2
        return execute(args)
    except SyncError as exc:
        print(f"[ERROR] {exc}", file=sys.stderr)
        return 1
    except KeyboardInterrupt:
        print("\n[CANCELADO] Operación interrumpida.", file=sys.stderr)
        return 130


if __name__ == "__main__":
    sys.exit(main())
