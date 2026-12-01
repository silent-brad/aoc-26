default:
    @just --list

b day:
    odin build day_{{day}}

r day:
    odin run day_{{day}}

t day:
    odin test day_{{day}}

f day:
    # odin check *.odin
    # odin strip-semicolon *.odin
    odinfmt day_{{day}} -w -config:odinfmt.json
