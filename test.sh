#!/bin/bash

total_succ=0
total=0

score_tests() {
    succ=0
    count=0

    for file in "$1"/*.tpc; do
        [ -f "$file" ] || continue
        ./bin/tpcas < "$file" > /dev/null 2>&1

        if [ $? -eq "$2" ]; then
            succ=$((succ + 1))
        else
            echo "FAILED: $file"
        fi

        count=$((count + 1))
    done

    echo "$3 $succ / $count"

    total_succ=$((total_succ + succ))
    total=$((total + count))
}

score_tests "./tests/good" 0 "Correct tests score:"
score_tests "./tests/syn-err" 1 "Grammatically incorrect tests score:"
score_tests "./tests/sem-err" 2 "Semantically incorrect tests score:"

echo
echo "Total score:"
echo "$total_succ / $total tests passed successfully"