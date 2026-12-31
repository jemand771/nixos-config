import re
import subprocess
from datetime import UTC, datetime

import humanize
from tabulate import tabulate

PROFILES = dict(  # noqa: C408
    selected="/nix/var/nix/profiles/system",
    current="/run/current-system",
    booted="/run/booted-system",
)
COMPONENTS = ["kernel", "initrd", "kernel-modules"]
COMPONENTS_TEXT = ["kernel-params"]

data: dict[str, dict[str, str]] = {}
now = datetime.now(tz=UTC)

for line in (
    subprocess.check_output(
        [
            "colmena",
            "exec",
            ";".join(
                cmd
                for profile, path in PROFILES.items()
                for cmd in [
                    f"echo {profile}: $(readlink -f {path} | xargs stat -c %Z)",
                    *(
                        f"echo {profile}-{c}: $(readlink -f {path}/{c})"
                        for c in COMPONENTS
                    ),
                    *(f"echo {profile}-{c}: $(cat {path}/{c} 2>/dev/null)" for c in COMPONENTS_TEXT),
                ]
            ),
        ],
        stderr=subprocess.STDOUT,
    )
    .decode()
    .splitlines()
):
    if not (m := re.match(r"(\S+) \| (\S+):\s*(.*)", line.strip())):
        continue
    host, key, value = m.groups()
    data.setdefault(host, {})
    data[host][key] = value


def status(hostdata: dict[str, str]):
    if any(
        hostdata[f"booted-{c}"] != hostdata[f"selected-{c}"]
        for c in [*COMPONENTS, *COMPONENTS_TEXT]
    ):
        return "reboot"
    if hostdata["current"] != hostdata["selected"]:
        return "switch"
    return "okay"


def when(ts: str):
    dt = datetime.fromtimestamp(int(ts), tz=UTC)
    if dt == now:
        return "now"
    h = humanize.time.naturaldelta(now - dt)
    if dt > now:
        return f"in {h}"
    return f"{h} ago"


print(
    tabulate(
        sorted(
            [
                dict(  # noqa: C408
                    host=host,
                    okay=status(hostdata),
                    booted=when(hostdata["booted"]),
                    current=when(hostdata["current"]),
                    selected=when(hostdata["selected"]),
                )
                for host, hostdata in data.items()
            ],
            key=lambda x: x["host"],
        ),
        headers="keys",
    )
)
