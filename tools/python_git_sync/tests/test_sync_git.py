#!/usr/bin/env python3
"""Pruebas locales del sincronizador; no usan redes ni credenciales reales."""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from typing import Optional, Union


SCRIPT = Path(__file__).resolve().parents[1] / "sync_git.py"


class SyncGitTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory(prefix="sgm python tests ")
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.home = self.root / "home"
        self.home.mkdir()
        self.gitconfig = self.root / "gitconfig"
        self.gitconfig.touch()
        self.real_git = shutil.which("git")
        if not self.real_git:
            self.fail("Git no está instalado")
        self.env = os.environ.copy()
        self.env.update(
            {
                "HOME": str(self.home),
                "GIT_CONFIG_GLOBAL": str(self.gitconfig),
                "GIT_CONFIG_NOSYSTEM": "1",
                "GIT_TERMINAL_PROMPT": "0",
                "PYTHONDONTWRITEBYTECODE": "1",
            }
        )

    def git(self, *args: object, cwd: Optional[Path] = None, check: bool = True) -> subprocess.CompletedProcess:
        result = subprocess.run(
            [self.real_git, *(str(arg) for arg in args)],
            cwd=str(cwd) if cwd else None,
            env=self.env,
            stdin=subprocess.DEVNULL,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            check=False,
        )
        if check and result.returncode != 0:
            self.fail(
                f"Git falló ({result.returncode}): {result.stderr}\n{result.stdout}"
            )
        return result

    def init_work(self, name: str, branch: str = "main") -> Path:
        path = self.root / name
        path.mkdir(parents=True)
        self.git("init", "-q", path)
        self.git("config", "user.name", "Prueba", cwd=path)
        self.git("config", "user.email", "prueba@example.invalid", cwd=path)
        self.git("checkout", "-q", "-b", branch, cwd=path)
        return path

    def commit(
        self,
        repo: Path,
        filename: str,
        content: str,
        message: str,
        *,
        author: str = "Autor Original",
        date: str = "2020-01-02T03:04:05+0000",
    ) -> str:
        path = repo / filename
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
        self.git("add", "--", filename, cwd=repo)
        env = self.env.copy()
        env.update(
            {
                "GIT_AUTHOR_NAME": author,
                "GIT_AUTHOR_EMAIL": "autor@example.invalid",
                "GIT_COMMITTER_NAME": "Comiter Original",
                "GIT_COMMITTER_EMAIL": "comiter@example.invalid",
                "GIT_AUTHOR_DATE": date,
                "GIT_COMMITTER_DATE": date,
            }
        )
        result = subprocess.run(
            [self.real_git, "commit", "-q", "-m", message],
            cwd=repo,
            env=env,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            check=False,
        )
        if result.returncode != 0:
            self.fail(f"No se pudo crear el commit: {result.stderr}")
        return self.git("rev-parse", "HEAD", cwd=repo).stdout.strip()

    def bare(self, name: str) -> Path:
        path = self.root / name
        self.git("init", "-q", "--bare", path)
        return path

    def clone(self, source: Path, name: str, branch: str = "main") -> Path:
        path = self.root / name
        self.git("clone", "-q", source, path)
        self.git("config", "user.name", "Prueba", cwd=path)
        self.git("config", "user.email", "prueba@example.invalid", cwd=path)
        local = self.git(
            "show-ref", "--verify", "--quiet", f"refs/heads/{branch}",
            cwd=path, check=False,
        )
        remote = self.git(
            "show-ref", "--verify", "--quiet", f"refs/remotes/origin/{branch}",
            cwd=path, check=False,
        )
        if local.returncode == 0:
            self.git("checkout", "-q", branch, cwd=path)
        elif remote.returncode == 0:
            self.git("checkout", "-q", "-b", branch, "--track", f"origin/{branch}", cwd=path)
        else:
            self.git("checkout", "-q", "-b", branch, cwd=path)
        return path

    def push(self, repo: Path, destination: Path, source: str, target: str) -> None:
        self.git("push", "-q", destination, f"{source}:refs/heads/{target}", cwd=repo)

    def sha(self, repo: Path, ref: str) -> str:
        return self.git("--git-dir", repo, "rev-parse", ref).stdout.strip()

    def ref_exists(self, repo: Path, ref: str) -> bool:
        return self.git(
            "--git-dir", repo, "show-ref", "--verify", "--quiet", ref, check=False
        ).returncode == 0

    def run_cli(
        self, *args: object, input_text: Optional[str] = None, env: Optional[dict] = None
    ) -> subprocess.CompletedProcess:
        return subprocess.run(
            [sys.executable, str(SCRIPT), *(str(arg) for arg in args)],
            cwd=self.root,
            env=env or self.env,
            input=input_text,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            timeout=45,
            check=False,
        )

    def sync_args(
        self,
        operation: str,
        source: Union[Path, str],
        source_branch: str,
        destination: Union[Path, str],
        destination_branch: str,
        *extra: object,
    ) -> tuple:
        return (
            operation,
            "--source",
            source,
            "--source-branch",
            source_branch,
            "--destination",
            destination,
            "--destination-branch",
            destination_branch,
            *extra,
        )

    def test_different_branch_names_preserve_sha_author_and_dates(self) -> None:
        source = self.init_work("origen con espacios", "main")
        first = self.commit(source, "carpeta/archivo.txt", "uno\n", "primer commit")
        second = self.commit(
            source,
            "otro archivo.txt",
            "dos\n",
            "segundo commit",
            author="Otra Autora",
            date="2021-02-03T04:05:06+0000",
        )
        destination = self.bare("destino con espacios.git")

        result = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "Rama_Destino", "--yes"
            )
        )

        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertEqual(self.sha(destination, "refs/heads/Rama_Destino"), second)
        self.assertNotEqual(first, second)
        metadata = self.git(
            "--git-dir", destination, "show", "-s", "--format=%an|%ae|%aI", "Rama_Destino"
        ).stdout.strip()
        self.assertEqual(metadata, "Otra Autora|autor@example.invalid|2021-02-03T04:05:06+00:00")
        self.assertTrue(self.ref_exists(source / ".git", "refs/heads/main"))

    def test_empty_destination_and_dry_run_do_not_publish(self) -> None:
        source = self.init_work("origen")
        sha = self.commit(source, "archivo", "contenido\n", "inicial")
        destination = self.bare("vacio.git")

        simulated = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "Nueva", "--dry-run"
            )
        )
        self.assertEqual(simulated.returncode, 0, simulated.stderr)
        self.assertIn("no tiene ramas", simulated.stdout)
        self.assertFalse(self.ref_exists(destination, "refs/heads/Nueva"))

        published = self.run_cli(
            *self.sync_args("sync", source, "main", destination, "Nueva", "--yes")
        )
        self.assertEqual(published.returncode, 0, published.stderr)
        self.assertEqual(self.sha(destination, "refs/heads/Nueva"), sha)

        nonempty = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "Otra", "--dry-run"
            )
        )
        self.assertEqual(nonempty.returncode, 0, nonempty.stderr)
        self.assertIn("sin tocar las demás ramas", nonempty.stdout)

    def test_fast_forward_and_destination_ahead_rejection(self) -> None:
        source = self.init_work("origen")
        first = self.commit(source, "archivo", "uno\n", "base")
        destination = self.bare("destino.git")
        self.push(source, destination, "main", "destino")
        self.git("--git-dir", destination, "symbolic-ref", "HEAD", "refs/heads/destino")
        second = self.commit(source, "archivo", "dos\n", "avance")

        updated = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "destino", "--yes"
            )
        )
        self.assertEqual(updated.returncode, 0, updated.stderr + updated.stdout)
        self.assertEqual(self.sha(destination, "refs/heads/destino"), second)
        self.git(
            "--git-dir", destination, "merge-base", "--is-ancestor", first, second
        )

        destination_work = self.clone(destination, "trabajo destino", "destino")
        third = self.commit(destination_work, "solo destino", "conservar\n", "commit destino")
        self.push(destination_work, destination, "destino", "destino")

        rejected = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "destino", "--yes"
            )
        )
        self.assertNotEqual(rejected.returncode, 0)
        self.assertIn("contiene commits", rejected.stdout + rejected.stderr)
        self.assertEqual(self.sha(destination, "refs/heads/destino"), third)

    def test_diverged_histories_are_rejected_without_merging(self) -> None:
        base = self.init_work("base")
        self.commit(base, "base", "base\n", "base")
        shared = self.bare("compartido.git")
        self.push(base, shared, "main", "base")
        self.git("--git-dir", shared, "symbolic-ref", "HEAD", "refs/heads/base")

        source = self.clone(shared, "origen divergente", "source")
        destination = self.clone(shared, "destino divergente", "dest")
        self.commit(source, "source", "source\n", "cambio source")
        destination_sha = self.commit(destination, "dest", "dest\n", "cambio dest")
        self.push(source, shared, "source", "source")
        self.push(destination, shared, "dest", "dest")

        result = self.run_cli(
            *self.sync_args(
                "sync", shared, "source", shared, "dest", "--yes"
            )
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("merge automático", result.stdout + result.stderr)
        self.assertEqual(self.sha(shared, "refs/heads/dest"), destination_sha)
        self.assertNotEqual(
            self.git("--git-dir", shared, "rev-parse", "refs/heads/dest").stdout.strip(),
            self.sha(shared, "refs/heads/source"),
        )

    def test_unrelated_initial_commit_is_rejected_and_explains_safe_alternative(self) -> None:
        source = self.init_work("origen independiente")
        self.commit(source, "origen", "origen\n", "origen")
        destination_work = self.init_work("destino independiente", "dest")
        destination_sha = self.commit(destination_work, "destino", "destino\n", "inicial destino")
        destination = self.bare("independiente.git")
        self.push(destination_work, destination, "dest", "dest")

        result = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "dest", "--yes"
            )
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("historial independiente", result.stdout + result.stderr)
        self.assertIn("rama", (result.stdout + result.stderr).lower())
        self.assertEqual(self.sha(destination, "refs/heads/dest"), destination_sha)

    def test_bidirectional_operations_use_independent_branch_names(self) -> None:
        gitlab = self.bare("gitlab local.git")
        github = self.bare("github local.git")
        seed = self.init_work("semilla")
        first = self.commit(seed, "archivo", "uno\n", "inicial")
        self.push(seed, gitlab, "main", "main")
        self.git("--git-dir", gitlab, "symbolic-ref", "HEAD", "refs/heads/main")

        forward = self.run_cli(
            *self.sync_args(
                "gitlab-to-github", gitlab, "main", github, "Proyecto", "--yes"
            )
        )
        self.assertEqual(forward.returncode, 0, forward.stderr + forward.stdout)
        self.assertEqual(self.sha(github, "refs/heads/Proyecto"), first)
        self.git("--git-dir", github, "symbolic-ref", "HEAD", "refs/heads/Proyecto")

        github_work = self.clone(github, "trabajo github", "Proyecto")
        second = self.commit(github_work, "archivo", "dos\n", "cambio github")
        self.push(github_work, github, "Proyecto", "Proyecto")

        backward = self.run_cli(
            *self.sync_args(
                "github-to-gitlab", github, "Proyecto", gitlab, "main", "--yes"
            )
        )
        self.assertEqual(backward.returncode, 0, backward.stderr + backward.stdout)
        self.assertEqual(self.sha(gitlab, "refs/heads/main"), second)

    def test_confirmation_can_cancel_without_publishing(self) -> None:
        source = self.init_work("origen cancelacion")
        self.commit(source, "archivo", "contenido\n", "inicial")
        destination = self.bare("cancelacion.git")

        result = self.run_cli(
            *self.sync_args("sync", source, "main", destination, "Nueva"),
            input_text="n\n",
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("CANCELADO", result.stderr)
        self.assertFalse(self.ref_exists(destination, "refs/heads/Nueva"))

    def test_connectivity_and_authentication_errors_do_not_leak_credentials(self) -> None:
        source = self.init_work("origen errores")
        self.commit(source, "archivo", "contenido\n", "inicial")
        missing = self.root / "no existe.git"
        connectivity = self.run_cli(
            *self.sync_args(
                "sync", source, "main", missing, "dest", "--yes"
            )
        )
        self.assertNotEqual(connectivity.returncode, 0)
        self.assertIn("No se pudo consultar", connectivity.stderr)

        fake_bin = self.root / "bin"
        fake_bin.mkdir()
        fake_git = fake_bin / "git"
        fake_git.write_text(
            "#!/usr/bin/env bash\n"
            "for arg in \"$@\"; do\n"
            "  if [ \"$arg\" = ls-remote ]; then\n"
            "    printf 'fatal: Authentication failed for https://user:secret@example.invalid/repo.git\\n' >&2\n"
            "    exit 128\n"
            "  fi\n"
            "done\n"
            f"exec {self.real_git} \"$@\"\n",
            encoding="utf-8",
        )
        fake_git.chmod(0o755)
        auth_env = self.env.copy()
        auth_env["PATH"] = str(fake_bin) + os.pathsep + auth_env["PATH"]
        secret_url = "https://user:secret@example.invalid/repo.git"
        authentication = self.run_cli(
            *self.sync_args(
                "sync", source, "main", secret_url, "dest", "--yes"
            ),
            env=auth_env,
        )
        output = authentication.stdout + authentication.stderr
        self.assertNotEqual(authentication.returncode, 0)
        self.assertNotIn("secret", output)
        self.assertNotIn(secret_url, output)
        self.assertIn("autenticación", output.lower())

    def test_include_tags_preserves_new_tags_without_overwriting(self) -> None:
        source = self.init_work("origen etiquetas")
        sha = self.commit(source, "archivo", "contenido\n", "inicial")
        self.git("tag", "v1.0", cwd=source)
        destination = self.bare("etiquetas.git")

        result = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "main", "--include-tags", "--yes"
            )
        )
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertEqual(self.sha(destination, "refs/tags/v1.0"), sha)
        self.assertEqual(self.sha(destination, "refs/heads/main"), sha)

    def test_all_branches_transfers_complete_history_and_keeps_destination_only_refs(self) -> None:
        source = self.init_work("origen completo", "main")
        main_sha = self.commit(source, "main", "main\n", "main")
        self.git("checkout", "-q", "-b", "feature", cwd=source)
        feature_sha = self.commit(source, "feature", "feature\n", "feature")
        destination = self.bare("destino completo.git")
        extra = self.init_work("rama solo destino", "solo_destino")
        extra_sha = self.commit(extra, "extra", "conservar\n", "extra")
        self.push(extra, destination, "solo_destino", "solo_destino")

        result = self.run_cli(
            "sync", "--source", source, "--destination", destination,
            "--all-branches", "--yes",
        )
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertEqual(self.sha(destination, "refs/heads/main"), main_sha)
        self.assertEqual(self.sha(destination, "refs/heads/feature"), feature_sha)
        self.assertEqual(self.sha(destination, "refs/heads/solo_destino"), extra_sha)

    def test_all_branches_rejects_the_whole_plan_if_one_branch_diverges(self) -> None:
        source = self.init_work("origen multiple")
        self.commit(source, "main", "main\n", "main")
        self.git("checkout", "-q", "-b", "feature", cwd=source)
        self.commit(source, "feature", "feature\n", "feature")
        destination_work = self.init_work("destino independiente", "feature")
        destination_sha = self.commit(destination_work, "feature", "independiente\n", "independiente")
        destination = self.bare("multiple.git")
        self.push(destination_work, destination, "feature", "feature")

        result = self.run_cli(
            "sync", "--source", source, "--destination", destination,
            "--all-branches", "--yes",
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Una o más ramas", result.stderr)
        self.assertFalse(self.ref_exists(destination, "refs/heads/main"))
        self.assertEqual(self.sha(destination, "refs/heads/feature"), destination_sha)

    def test_tag_conflict_prevents_branch_publication(self) -> None:
        source = self.init_work("origen etiqueta conflicto")
        self.commit(source, "archivo", "origen\n", "origen")
        self.git("tag", "v1", cwd=source)
        other = self.init_work("otro etiqueta", "other")
        other_sha = self.commit(other, "otro", "otro\n", "otro")
        self.git("tag", "v1", cwd=other)
        destination = self.bare("conflicto etiquetas.git")
        self.push(other, destination, "other", "other")
        self.git(
            "push", "-q", destination, "refs/tags/v1:refs/tags/v1", cwd=other
        )

        result = self.run_cli(
            *self.sync_args(
                "sync", source, "main", destination, "main", "--include-tags", "--yes"
            )
        )
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("etiqueta", (result.stdout + result.stderr).lower())
        self.assertFalse(self.ref_exists(destination, "refs/heads/main"))
        self.assertEqual(self.sha(destination, "refs/tags/v1"), other_sha)

    def test_interactive_menu_supports_spanish_dry_run(self) -> None:
        source = self.init_work("origen interactivo")
        self.commit(source, "archivo", "contenido\n", "inicial")
        destination = self.bare("interactivo.git")
        answers = (
            f"1\n{source}\n{destination}\nn\nmain\nNueva\ns\nn\n"
        )
        result = self.run_cli(input_text=answers)
        self.assertEqual(result.returncode, 0, result.stderr + result.stdout)
        self.assertIn("SINCRONIZADOR GIT", result.stdout)
        self.assertIn("Simulación", result.stdout)
        self.assertFalse(self.ref_exists(destination, "refs/heads/Nueva"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
