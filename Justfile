default:
    @just --list

# Check shared script behavior using a disposable Meson project.
test:
    bash tests/smoke.sh
