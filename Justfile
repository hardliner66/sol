exe := if os() == "windows" { ".exe" } else { "" }
mkdir := if os() == "windows" { "if not exist build mkdir build" } else { "mkdir -p build" }

default: test

test:
    {{mkdir}}
    odin test tests -out:build/tests{{exe}} -vet -all-packages -debug

demo:
    {{mkdir}}
    odin build demo -out:build/demo{{exe}} -debug
    ./build/demo{{exe}}
