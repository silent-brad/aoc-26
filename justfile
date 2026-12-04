default:
    @just --list

r day:
    odin run -o:speed day_{{day}}

t day:
    odin test day_{{day}}

f day:
    # odin check *.odin
    # odin strip-semicolon *.odin
    odinfmt day_{{day}} -w -config:odinfmt.json
