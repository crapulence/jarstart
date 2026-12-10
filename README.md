# jarstart

Build and run a Maven application from your terminal. Jarstart finds executable JARs, streams the selected application's logs, and manages its Java process.

## Install

Requires Zsh with the `zsh/system` module, Maven, a JDK compatible with your application, and the `unzip`, `shasum` and `uuidgen` commands.

```sh
git clone https://github.com/crapulence/jarstart.git
mkdir -p "$HOME/.local/bin"
install -m 755 jarstart/jarstart "$HOME/.local/bin/jarstart"
```

If needed, add this line to your shell startup file and open a new terminal.

```sh
export PATH="$HOME/.local/bin:$PATH"
```

## Run

From a Maven project root:

```sh
jarstart
jarstart --select
jarstart app/target/app.jar -pl app -am -DskipTests
jarstart --select -Pdev -- --server.port=8081
```

- Without a JAR path, jarstart runs `mvn package -DskipTests` and checks JAR manifests under Maven modules' `target` directories. A single executable JAR is selected automatically. If there are several, jarstart prefers a unique matching JAR from a top-level `*-admin` module.
- Use `--select` to show every candidate in an interactive terminal. Move with the arrow keys and press Enter to launch. Use an explicit JAR path for non-interactive runs or custom output directories.
- The first Ctrl+C requests graceful shutdown. Press Ctrl+C again to force the same Java process to exit if shutdown hangs. Forced shutdown skips any remaining application cleanup.
- An existing instance launched by jarstart is stopped after packaging succeeds. If another process owns the port, Java reports the conflict. For Spring Boot, pass `-- --server.port=8081` with an explicit JAR path or `--select` to use a different port.

Logs and process records are stored under `${XDG_CACHE_HOME:-$HOME/.cache}/jar-restart`.
