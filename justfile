default:
    @just --list

# Build all targets
b day:
    odin build day_{{day}}

# Run the toy interpreter
r day:
    odin run day_{{day}}

f day:
    # odin check *.odin
    # odin strip-semicolon *.odin
    odinfmt day_{{day}} -w -config:odinfmt.json
