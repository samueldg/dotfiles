import os
import shutil
import tempfile
from contextlib import contextmanager

from xonsh.tools import chdir
from pathlib import Path

source-bash ~/.bash_profile --overwrite-alias

xontrib load vox

# Customize multiline prompt appearance
$MULTILINE_PROMPT = "`·.,¸,.·*¯`·.,¸,.·*¯"

# Custom prompt_toolkit style definitions
$XONSH_STYLE_OVERRIDES["completion-menu"] = "bg:#333333 #EEEEEE"

# Add Homebrew bash completions path
$BASH_COMPLETIONS.insert(0, "/opt/homebrew/etc/bash_completion.d")

# Python exception handling
$XONSH_TRACEBACK_LOGFILE = None
$XONSH_SHOW_TRACEBACK = False

SCRIPTS_DIR = Path("~/dev/scripts").expanduser()


def _which(cmd):
    # $PATH is not mirrored to os.environ ($UPDATE_OS_ENVIRON is False), so
    # shutil.which would miss directories added by source-bash.
    return shutil.which(cmd, path=os.pathsep.join($PATH))


@contextmanager
def temp_fifo():
    """Create a temporary FIFO that auto-cleans on exit"""
    with tempfile.TemporaryDirectory() as tmpdir:
        fifo_path = os.path.join(tmpdir, 'myfifo')
        os.mkfifo(fifo_path)
        yield fifo_path


@aliases.register("fuck")
def _fuck(args, stdin=None):
    sudo @$(history show -1)


@aliases.register("upall")
def _upall(args, stdin=None):
    if _which("chezmoi"):
        rich -p "Updating chezmoi" --panel "rounded" --panel-style "green"
        chezmoi update -v --no-pager
    if _which("brew"):
        rich -p "Updating Homebrew" --panel "rounded" --panel-style "green"
        brew update
        brew upgrade --yes
    if _which("gcloud"):
        rich -p "Updating gcloud" --panel "rounded" --panel-style "green"
        gcloud components update --quiet
    if _which("uv"):
        rich -p "Updating uv" --panel "rounded" --panel-style "green"
        uv self update
        uv tool upgrade --all
        uv python upgrade
    if _which("claude"):
        rich -p "Updating Claude Code" --panel "rounded" --panel-style "green"
        claude update
    if _which("codex"):
        rich -p "Updating Codex CLI" --panel "rounded" --panel-style "green"
        # codex update prompts only when stdin is a TTY; detach it to run non-interactively
        with @.env.swap(CODEX_NON_INTERACTIVE="1"):
            codex update < /dev/null
    if _which("bt"):
        rich -p "Updating Braintrust CLI" --panel "rounded" --panel-style "green"
        bt update < /dev/null
    if _which("amp"):
        rich -p "Updating Amp CLI" --panel "rounded" --panel-style "green"
        amp update < /dev/null


@aliases.register("cw")
def _cw(args, stdin=None):
    directory = args[0] if args else "."

    if gf`{directory}/*.code-workspace`:
        code @(gf`{directory}/*.code-workspace`[0])
    else:
        code @(directory)

@aliases.register("llmd")
def _llmd(args):
    with temp_fifo() as fifo:
        uv run f"{SCRIPTS_DIR}/md_stream_textual.py" f"{fifo}" &
        llm @(args) > f"{fifo}"

@aliases.register("rufff")
def _rufff(args):
    ruff check . && ruff format --check .

if _which("starship"):
    execx($(starship init xonsh))
