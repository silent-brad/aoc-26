default:
    @just --list

r day:
    odin run day_{{day}}

t day:
    odin test day_{{day}}

c day:
    odin check day_{{day}}

f day:
    # odin strip-semicolon *.odin
    odinfmt day_{{day}} -w -config:odinfmt.json
