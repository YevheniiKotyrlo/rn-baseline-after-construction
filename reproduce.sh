#!/usr/bin/env bash

# Exit 1 while a leaf whose props ask for a baseline only after its first layout sits on its bottom edge in a row
# aligned on baselines, 0 once it sits on the baseline it answers, 2 when another step fails.
set -u

package=com.reproducerapp
# The run's scratch folder, which the exit trap removes.
work=""

fail_step() {
    echo "step failed: $1"
    exit 2
}

# The path as the platform's own programs take it: Git Bash's /c/... becomes C:/... for node on Windows.
native_path() {
    if command -v cygpath > /dev/null; then
        cygpath -m "$1"
    else
        printf '%s\n' "$1"
    fi
}

# Sets the named variable to a device property, without the carriage return adb's shell ends it with.
read_device_property() {
    local value
    value="$(adb shell getprop "$2")" || fail_step "adb shell getprop $2: ${value}"
    printf -v "$1" '%s' "${value//$'\r'/}"
}

# Sets `line` to the last line the app logged for the row and the answersBaseline value given.
read_layout_line() {
    line="$(sed -nE "s/.*baseline-reproducer: ($2 answersBaseline=$3 box y=[-0-9.]+ leaf y=[-0-9.]+).*/\\1/p" "$1")"
    line="${line##*$'\n'}"
}

# Prints "<box top> <leaf top>" of a layout line.
tops_of() {
    sed -E 's/.*box y=([-0-9.]+) leaf y=([-0-9.]+).*/\1 \2/' <<< "$1"
}

main() {
    local here app
    here="$(cd "$(dirname "$0")" && pwd)"
    app="${here}/ReproducerApp"
    work="$(mktemp -d)"
    trap 'if [[ -n "${work}" ]]; then rm -rf "${work}"; fi' EXIT

    local system node_version java_version
    system="$(uname -sm)"
    node_version="$(node --version 2>&1)" || fail_step "node --version: ${node_version}"
    java_version="$(java -version 2>&1)" || fail_step "java -version: ${java_version}"
    echo "${system}, node ${node_version}, ${java_version%%$'\n'*}"

    local device_state
    device_state="$(adb get-state 2>&1)"
    [[ "${device_state}" == "device" ]] || fail_step "adb get-state: ${device_state}"
    local model release sdk abi
    read_device_property model ro.product.model
    read_device_property release ro.build.version.release
    read_device_property sdk ro.build.version.sdk
    read_device_property abi ro.product.cpu.abi
    echo "device: ${model}, Android ${release} (API ${sdk}), ${abi}"

    local install_output react_native_version
    install_output="$(cd "${app}" && yarn install --frozen-lockfile --non-interactive 2>&1)" ||
        { printf '%s\n' "${install_output}" | tail -n 20; fail_step "yarn install"; }
    react_native_version="$(cd "${app}" && node -p 'require("react-native/package.json").version' 2>&1)" ||
        fail_step "reading react-native's version: ${react_native_version}"
    echo "react-native ${react_native_version}"

    echo "== ./gradlew :app:assembleRelease -PreactNativeArchitectures=${abi}"
    local build_output
    build_output="$(cd "${app}/android" && ./gradlew --no-daemon --console=plain :app:assembleRelease \
        "-PreactNativeArchitectures=${abi}" 2>&1)" ||
        { printf '%s\n' "${build_output}" | tail -n 40; fail_step "the release build"; }

    local apk install_result
    apk="$(native_path "${app}/android/app/build/outputs/apk/release/app-release.apk")"
    install_result="$(adb install -r "${apk}" 2>&1)" || fail_step "adb install: ${install_result}"

    adb shell am force-stop "${package}"
    adb logcat -c || fail_step "adb logcat -c"
    adb shell am start -W -n "${package}/.MainActivity" > /dev/null || fail_step "starting ${package}"
    # Waits for the line the second row logs once its props ask for a baseline, for at most 60 s.
    local log="${work}/logcat.txt" line="" watcher
    adb logcat -s ReactNativeJS:I -m 1 -e "baseline-reproducer: after-first-layout answersBaseline=true " \
        > /dev/null 2>&1 &
    watcher=$!
    (
        trap 'kill "${sleeper}" 2> /dev/null; exit 0' TERM
        sleep 60 &
        sleeper=$!
        wait "${sleeper}" && kill "${watcher}" 2> /dev/null
    ) &
    local deadline=$!
    wait "${watcher}"
    kill "${deadline}" 2> /dev/null
    adb logcat -d -s ReactNativeJS:I > "${log}" 2> /dev/null
    read_layout_line "${log}" after-first-layout true
    [[ -n "${line}" ]] || fail_step "the app logged no layout after the props change within 60 s"
    local control before after
    read_layout_line "${log}" from-the-start true
    control="${line}"
    read_layout_line "${log}" after-first-layout false
    before="${line}"
    read_layout_line "${log}" after-first-layout true
    after="${line}"
    [[ -n "${control}" && -n "${before}" ]] || fail_step "the app logged no layout of each row"
    printf '%s\n' "${control}" "${before}" "${after}"

    local shot="${here}/screenshot.png"
    adb exec-out screencap -p > "${shot}" 2> /dev/null && [[ -s "${shot}" ]] || fail_step "adb exec-out screencap -p"
    echo "screenshot: screenshot.png"

    local control_tops after_tops
    control_tops="$(tops_of "${control}")" || fail_step "reading ${control}"
    after_tops="$(tops_of "${after}")" || fail_step "reading ${after}"
    [[ "${control_tops}" == "0 20" ]] ||
        fail_step "the leaf that answers its baseline from its first props sits at ${control_tops}, not at 0 20"
    case "${after_tops}" in
        "40 0")
            echo "after its props change, the leaf sits on its bottom edge: box y=40, leaf y=0, where its baseline puts it at box y=0, leaf y=20"
            exit 1
            ;;
        "0 20")
            echo "after its props change, the leaf sits on its baseline: box y=0, leaf y=20"
            exit 0
            ;;
        *) fail_step "after its props change, box and leaf sit at ${after_tops}, neither layout" ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
