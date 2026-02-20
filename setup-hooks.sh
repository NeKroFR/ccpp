#!/bin/bash
set -e

MARKER="# cc-cpp-hook"

if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: must be run from inside a git repository" >&2
    exit 1
fi

GIT_HOOKS="$(git rev-parse --git-dir)/hooks"

hook_content() {
    case "$1" in
        pre-commit) cat << 'EOF'
#!/bin/bash
# cc-cpp-hook: rename staged .cpp -> .cc in index before commit
git diff --cached --name-only | grep '\.cpp$' | while read f; do
    cc="${f%.cpp}.cc"
    cp "$f" "$cc"
    git add "$cc"
    git rm --cached "$f"
done
EOF
        ;;
        post-commit) cat << 'EOF'
#!/bin/bash
# cc-cpp-hook: rename .cc -> .cpp in working tree after commit
git show --name-only --format='' HEAD | grep '\.cc$' | while read f; do
    cpp="${f%.cc}.cpp"
    [ -f "$f" ] && mv "$f" "$cpp"
done
EOF
        ;;
        post-checkout) cat << 'EOF'
#!/bin/bash
# cc-cpp-hook: rename .cc -> .cpp in working tree after checkout
find . -name "*.cc" -not -path "./.git/*" | while read f; do
    mv "$f" "${f%.cc}.cpp"
done
EOF
        ;;
        post-merge) cat << 'EOF'
#!/bin/bash
# cc-cpp-hook: rename .cc -> .cpp in working tree after pull/merge
find . -name "*.cc" -not -path "./.git/*" | while read f; do
    mv "$f" "${f%.cc}.cpp"
done
EOF
        ;;
    esac
}

install_hook() {
    local hook="$1"
    local dst="$GIT_HOOKS/$hook"

    # Already installed: skip
    if [ -f "$dst" ] && grep -q "$MARKER" "$dst"; then
        echo "[skipped]   $hook - already installed"
        return
    fi

    # No existing hook: write directly
    if [ ! -f "$dst" ]; then
        hook_content "$hook" > "$dst"
        chmod +x "$dst"
        echo "[installed] $hook"
        return
    fi

    # Existing hook: backup and chain
    local backup="${dst}.pre-existing"
    mv "$dst" "$backup"
    chmod +x "$backup"
    {
        echo "#!/bin/bash"
        echo "$MARKER"
        echo ""
        echo "# Run pre-existing hook first and abort if it fails"
        echo "\"$backup\" \"\$@\""
        echo 'status=$?; [ $status -ne 0 ] && exit $status'
        echo ""
        hook_content "$hook" | tail -n +2  # skip shebang
    } > "$dst"
    chmod +x "$dst"
    echo "[chained]   $hook - existing preserved as ${hook}.pre-existing"
}

for hook in pre-commit post-commit post-checkout post-merge; do
    install_hook "$hook"
done

echo ""
echo "Done. Hooks active in $GIT_HOOKS"

echo ""
echo "Renaming .cc files to .cpp in current repo..."
find . -name "*.cc" -not -path "./.git/*" | while read f; do
    mv "$f" "${f%.cc}.cpp"
    echo "  renamed: $f -> ${f%.cc}.cpp"
done
echo "Rename complete."
