# ~/.config/fish/functions/code.fish
#
# Open VS Code with the right profile for the project type.
#
#   code .            -> detects the project type and opens it in its profile
#   code ~/projects/x -> same, for another folder
#   code file.py      -> unchanged (files open in the current window)
#   code --profile X  -> unchanged (your choice wins)
#
# Detection order (first match wins):
#   .vscode-profile file  -> the profile name written inside it (override)
#   pubspec.yaml          -> Flutter
#   go.mod                -> Go
#   pyproject.toml, requirements.txt, setup.py, manage.py, uv.lock, Pipfile -> Python
#   package.json          -> JS
#   nothing found         -> Default profile
#
# Scripts that call `code` (for example setup-profiles.sh) are not affected:
# they run in bash and use the real binary.

function code --description 'VS Code with automatic profile selection'
    # Only handle "code <one existing folder>". Pass everything else through.
    if test (count $argv) -ne 1
        or string match -q -- '-*' $argv[1]
        or not test -d $argv[1]
        command code $argv
        return
    end

    set -l dir $argv[1]
    set -l profile (__vscode_detect_profile $dir)

    if test -z "$profile"
        command code $dir
        return
    end

    if not __vscode_profile_exists $profile
        echo "code: profile '$profile' not found; opening in Default" >&2
        command code $dir
        return
    end

    echo "code: $profile profile" >&2
    command code --profile $profile $dir
end


# Print the profile name for a folder, or nothing for Default.
function __vscode_detect_profile --argument-names dir
    # Per-project override, for monorepos or unusual layouts.
    if test -f $dir/.vscode-profile
        read -l name <$dir/.vscode-profile
        string trim -- $name
        return
    end

    if test -f $dir/pubspec.yaml
        echo Flutter
        return
    end

    if test -f $dir/go.mod
        echo Go
        return
    end

    for marker in pyproject.toml requirements.txt setup.py manage.py uv.lock Pipfile
        if test -f $dir/$marker
            echo Python
            return
        end
    end

    if test -f $dir/package.json
        echo JS
        return
    end
end


# True if a VS Code profile with this name exists.
# Guards against typos: `code --profile <unknown>` would create a new, empty profile.
function __vscode_profile_exists --argument-names name
    set -l storage ~/.config/Code/User/globalStorage/storage.json
    # If the file is missing or its layout changes, do not block opening.
    test -f $storage; or return 0
    grep -q -- "\"name\": *\"$name\"" $storage
end
