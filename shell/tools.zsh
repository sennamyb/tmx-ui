# ==========================================================
#  tmx-ui // Full-Stack & Android Developer Utilities
# ==========================================================

# 1. Turbo Gradle runner (auto JAVA_HOME, /sdcard noexec bypass & build acceleration)
gbuild() {
    local target_dir="$PWD"
    local task="assembleDebug"

    if [[ -d "$1" ]]; then
        target_dir="$(cd "$1" && pwd)"
        task="${2:-assembleDebug}"
    elif [[ -n "$1" ]]; then
        task="$1"
    fi

    local dir="$target_dir"
    while [[ "$dir" != "/" && ! -f "$dir/gradlew" ]]; do
        dir="$(dirname "$dir")"
    done

    if [[ ! -f "$dir/gradlew" ]]; then
        echo -e "\033[0;31m[-]\033[0m gradlew not found in $target_dir or parent directories."
        return 1
    fi

    # Auto-detect JAVA_HOME if java is not in PATH
    if ! command -v java >/dev/null 2>&1 && [[ -z "$JAVA_HOME" ]]; then
        local jdk_candidates=(
            /data/data/com.termux/files/usr/lib/jvm/java-*(N)
            /data/data/com.termux/files/usr/opt/openjdk*(N)
            /data/data/com.tom.rv2ide/files/usr/lib/jvm/java-*(N)
        )
        for j in "${jdk_candidates[@]}"; do
            if [[ -x "$j/bin/java" ]]; then
                export JAVA_HOME="$j"
                export PATH="$JAVA_HOME/bin:$PATH"
                echo -e "\033[0;32m[+]\033[0m auto-detected JAVA_HOME: $JAVA_HOME"
                break
            fi
        done
    fi

    if ! command -v java >/dev/null 2>&1; then
        echo -e "\033[0;31m[-]\033[0m java/jdk not found. install via: \033[1;37mpkg install openjdk-17\033[0m"
        return 1
    fi

    # Turbo Gradle acceleration flags & JVM tuning
    local cores=$(nproc 2>/dev/null || echo 4)
    local extra_flags=(--daemon --parallel --max-workers="$cores" --build-cache)
    [[ "$task" == "assembleDebug" ]] && extra_flags+=(-x lint -x test)

    export GRADLE_OPTS="${GRADLE_OPTS:--Xmx2048m -XX:+UseParallelGC -Dfile.encoding=UTF-8}"

    echo -e "\033[1;31m[GRADLE TURBO]\033[0m '$task' (${cores} threads + cache) in $dir..."
    (cd "$dir" && bash ./gradlew "$task" "${extra_flags[@]}")
}

# 2. Auto-detect local Android NDK & export clang/cmake PATH
ndk-env() {
    local search_paths=(
        "$HOME/android-sdk/ndk"
        "/storage/emulated/0/android-sdk/ndk"
        "/data/data/com.tom.rv2ide/files/home/android-sdk/ndk"
    )
    local found_ndk=""
    for base in "${search_paths[@]}"; do
        if [[ -d "$base" ]]; then
            found_ndk=$(ls -1d "$base"/* 2>/dev/null | sort -V | tail -n 1)
            [[ -n "$found_ndk" ]] && break
        fi
    done
    [[ -z "$found_ndk" ]] && echo -e "\033[0;31m[-]\033[0m local android ndk not found." && return 1
    export ANDROID_NDK_HOME="$found_ndk"
    local llvm_bin="$found_ndk/toolchains/llvm/prebuilt/linux-aarch64/bin"
    [[ -d "$llvm_bin" ]] && export PATH="$llvm_bin:$PATH"
    echo -e "\033[0;32m[+]\033[0m ANDROID_NDK_HOME: \033[1;37m$ANDROID_NDK_HOME\033[0m"
}

# 3. Quick APK metadata inspector
apk-info() {
    [[ ! -f "$1" ]] && echo -e "\033[0;31m[-]\033[0m apk '$1' not found." && return 1
    local size=$(du -h "$1" | awk '{print $1}')
    echo -e "\033[1;31m[APK]\033[0m File : \033[1;37m$1\033[0m ($size)"
    if command -v aapt >/dev/null 2>&1; then
        aapt dump badging "$1" | grep -E "package:|sdkVersion:|targetSdkVersion:"
    else
        unzip -l "$1" | grep -E "AndroidManifest.xml|classes.*\.dex|lib/.*\.so"
    fi
}

# 4. Multi-language instant project scaffolder (cpp, py, node, sh)
proj-init() {
    local lang="$1"
    local name="${2:-my_project}"
    [[ -z "$lang" ]] && echo -e "\033[1;33m[!]\033[0m usage: proj-init <cpp|py|node|sh> [name]" && return 1
    mkdir -p "$name" && cd "$name" && git init -q
    case "$lang" in
        cpp)
            mkdir -p src
            printf "cmake_minimum_required(VERSION 3.20)\nproject(%s LANGUAGES CXX)\nset(CMAKE_CXX_STANDARD 20)\nadd_executable(%s src/main.cpp)\n" "$name" "$name" > CMakeLists.txt
            printf '#include <iostream>\nint main() { std::cout << "ready\\n"; return 0; }\n' > src/main.cpp
            printf "build/\n.cache/\n" > .gitignore ;;
        py)
            mkdir -p src tests
            printf 'def main():\n    print("ready")\n\nif __name__ == "__main__":\n    main()\n' > src/main.py
            printf "__pycache__/\n.venv/\n*.pyc\n" > .gitignore ;;
        node)
            mkdir -p src
            printf '{\n  "name": "%s",\n  "version": "1.0.0",\n  "type": "module"\n}\n' "$name" > package.json
            printf 'console.log("ready");\n' > src/index.js
            printf "node_modules/\n.env\n" > .gitignore ;;
        sh)
            printf '#!/data/data/com.termux/files/usr/bin/bash\nset -e\necho "ready"\n' > main.sh && chmod +x main.sh
            printf "*.log\n" > .gitignore ;;
        *)
            echo -e "\033[0;31m[-]\033[0m choose: cpp, py, node, sh" && return 1 ;;
    esac
    echo -e "\033[0;32m[+]\033[0m initialized '$lang' project in ./$name"
}

cmake-build() {
    [[ ! -f "CMakeLists.txt" ]] && echo -e "\033[0;31m[-]\033[0m CMakeLists.txt not found." && return 1
    cmake -B build && cmake --build build -j"$(nproc)"
}

# 5. Git workflow helpers
gitpush() {
    ! git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo -e "\033[0;31m[-]\033[0m not a git repo." && return 1
    git add . && git commit -m "${1:-update}" && git push
}

gitundo() {
    ! git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo -e "\033[0;31m[-]\033[0m not a git repo." && return 1
    git reset --soft HEAD~1 && echo -e "\033[0;32m[+]\033[0m last commit undone."
}

git-sync() {
    ! git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo -e "\033[0;31m[-]\033[0m not a git repo." && return 1
    local b=$(git branch --show-current)
    git fetch --all --prune && git pull --rebase origin "$b"
}

git-clean-branches() {
    ! git rev-parse --is-inside-work-tree >/dev/null 2>&1 && echo -e "\033[0;31m[-]\033[0m not a git repo." && return 1
    git branch --merged | grep -Ev "(^\*|main|master|dev)" | xargs -r git branch -d
    echo -e "\033[0;32m[+]\033[0m merged branches cleaned."
}

# 6. Toolchain audit & command benchmark
env-check() {
    echo -e "\n\033[1;31mTMX-UI // TOOLCHAIN AUDIT\033[0m"
    echo -e "\033[0;90m──────────────────────────────────────────────\033[0m"
    for t in git clang cmake python3 node java adb gradle; do
        if command -v "$t" >/dev/null 2>&1; then
            local ver=$("$t" --version 2>&1 | head -n 1 | cut -c 1-34)
            printf "  \033[0;32m[OK]\033[0m %-8s \033[0;90m%s\033[0m\n" "$t" "$ver"
        else
            printf "  \033[0;90m[--] %-8s not installed\033[0m\n" "$t"
        fi
    done
    echo -e "\033[0;90m──────────────────────────────────────────────\033[0m\n"
}

bench-cmd() {
    [[ -z "$1" ]] && echo -e "\033[1;33m[!]\033[0m usage: bench-cmd \"<command>\"" && return 1
    local s=$(date +%s%N)
    eval "$1"
    local e=$(date +%s%N)
    echo -e "\033[1;31m[BENCH]\033[0m elapsed: \033[1;37m$(( (e - s) / 1000000 )) ms\033[0m"
}

# 7. JSON formatter, SSH generator & ADB logcat
json-fmt() {
    [[ ! -f "$1" ]] && echo -e "\033[0;31m[-]\033[0m file '$1' not found." && return 1
    python3 -m json.tool "$1"
}

ssh-gen() {
    local k="$HOME/.ssh/id_ed25519"
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    [[ ! -f "$k" ]] && ssh-keygen -t ed25519 -C "${1:-dev@termux}" -f "$k" -N ""
    cat "${k}.pub"
    command -v termux-clipboard-set >/dev/null 2>&1 && cat "${k}.pub" | termux-clipboard-set && echo -e "\033[0;32m[+]\033[0m copied to clipboard."
}

logcat-app() {
    [[ -z "$1" ]] && echo -e "\033[1;33m[!]\033[0m usage: logcat-app <package.name>" && return 1
    local pid=$(adb shell pidof -s "$1" 2>/dev/null)
    [[ -z "$pid" ]] && echo -e "\033[0;31m[-]\033[0m app not running or adb disconnected." && return 1
    adb logcat --pid="$pid" -v color
}

# 8. HTTP dev server, network, port killer, archive & hash
serve() {
    local p="${1:-8000}"
    local ip=$(ip route get 1.1.1.1 2>/dev/null | awk '{print $7; exit}')
    echo -e "\033[1;31m[HTTP]\033[0m http://${ip:-127.0.0.1}:$p"
    python3 -m http.server "$p"
}

netinfo() {
    local lip=$(ip route get 1.1.1.1 2>/dev/null | awk '{print $7; exit}')
    local pip=$(curl -fsSL --max-time 3 https://ifconfig.me 2>/dev/null || echo "offline")
    echo -e "\033[1;31m[NET]\033[0m Local  : \033[1;37m${lip:-n/a}\033[0m | Public : \033[1;37m${pip}\033[0m"
}

killport() {
    [[ -z "$1" ]] && echo -e "\033[1;33m[!]\033[0m usage: killport <port>" && return 1
    local pid=$(lsof -t -i:"$1" 2>/dev/null || fuser "$1"/tcp 2>/dev/null)
    [[ -n "$pid" ]] && kill -9 $pid && echo -e "\033[0;32m[+]\033[0m killed port $1" || echo -e "\033[0;90m[*]\033[0m port $1 free"
}

extract() {
    [[ ! -f "$1" ]] && echo -e "\033[0;31m[-]\033[0m '$1' not found." && return 1
    case "$1" in
        *.tar.bz2|*.tbz2) tar xjf "$1" ;;
        *.tar.gz|*.tgz)   tar xzf "$1" ;;
        *.tar.xz)         tar xJf "$1" ;;
        *.tar.zst)        tar --zstd -xf "$1" ;;
        *.zip)            unzip "$1" ;;
        *.7z)             7z x "$1" ;;
        *.rar)            unrar x "$1" ;;
        *.tar)            tar xf "$1" ;;
        *.gz)             gunzip "$1" ;;
        *.bz2)            bunzip2 "$1" ;;
        *)                echo -e "\033[0;31m[-]\033[0m unsupported format" ;;
    esac
}

verify() {
    [[ ! -f "$1" ]] && echo -e "\033[0;31m[-]\033[0m '$1' not found." && return 1
    local sha=$(sha256sum "$1" | awk '{print $1}')
    echo -e "\033[1;31m[SHA256]\033[0m $sha"
    [[ -n "$2" ]] && { [[ "${sha:l}" == "${2:l}" ]] && echo -e "\033[0;32m[+]\033[0m MATCHED." || echo -e "\033[0;31m[-]\033[0m MISMATCH!"; }
}

# 9. Quick reference sheet
tmx-help() {
    echo -e "\n\033[1;31mTMX-UI // DEVELOPER WORKSTATION TOOLKIT\033[0m"
    echo -e "\033[0;90m─────────────────────────────────────────────────────\033[0m"
    echo -e "  \033[1;37mgbuild [task]\033[0m         run gradlew from any subfolder"
    echo -e "  \033[1;37mndk-env\033[0m               export local android ndk & clang"
    echo -e "  \033[1;37mapk-info <file.apk>\033[0m   inspect apk package, sdk & libs"
    echo -e "  \033[1;37mproj-init <lang> [n]\033[0m  scaffold cpp, py, node, or sh repo"
    echo -e "  \033[1;37mcmake-build\033[0m           compile cmake project using all cores"
    echo -e "  \033[1;37mgitpush \"msg\"\033[0m         stage, commit & push in one step"
    echo -e "  \033[1;37mgitundo / git-sync\033[0m    soft-reset commit or rebase remote"
    echo -e "  \033[1;37mgit-clean-branches\033[0m    prune merged local git branches"
    echo -e "  \033[1;37menv-check\033[0m             audit installed dev compilers & tools"
    echo -e "  \033[1;37mbench-cmd \"<cmd>\"\033[0m     measure command runtime in ms"
    echo -e "  \033[1;37mjson-fmt <file>\033[0m       format and validate json file"
    echo -e "  \033[1;37mssh-gen [email]\033[0m       create ed25519 key & copy to clipboard"
    echo -e "  \033[1;37mlogcat-app <pkg>\033[0m      stream filtered adb logcat by pid"
    echo -e "  \033[1;37mserve / killport\033[0m      run local http server or free a port"
    echo -e "  \033[1;37mextract / verify\033[0m      unpack archives or verify sha256"
    echo -e "\033[0;90m─────────────────────────────────────────────────────\033[0m\n"
}
