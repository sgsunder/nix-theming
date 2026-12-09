from typing import Callable

from _util import Helpers  # pyright: ignore[reportImplicitRelativeImport]

fetchers: dict[str, Callable[[], None]] = dict[str, Callable[[], None]]()


def fetcher(key: str) -> Callable[[Callable[[], None]], Callable[[], None]]:
    def decorator(fn: Callable[[], None]) -> Callable[[], None]:
        fetchers[key] = fn
        return fn

    return decorator


@fetcher("gnome-shader-effects")
def gnome_shader_effects() -> None:
    owner = "murat-cileli"
    repo = "gnome-shell-extension-shader-effects"
    rev = Helpers.github_branch_latest_commit(owner, repo, "main")
    Helpers.prefetch_github(owner, repo, rev, destination="gnome-shader-effects")


if __name__ == "__main__":
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("fetchers", nargs="*", choices=[*fetchers, []], metavar="FETCHER")
    args = parser.parse_args()

    selected: list[str] = args.fetchers or list(fetchers)
    for key in selected:
        fetchers[key]()
