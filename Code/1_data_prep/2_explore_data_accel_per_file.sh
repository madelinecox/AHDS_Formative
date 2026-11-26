#!/bin/bash

file="$1"

echo "Checking file: $file"

# Look at the top of the file
head "$file"

# Check the column headers
sed -n '2p' "$file"

# Check the number of columns in the header
awk -F '\t' 'NR == 2 {print NF; exit}' "$file"

# Check the number of rows
wc -l "$file"

# Identify rows with an incorrect number of columns
awk -F '\t' 'NR > 2 && NF != 8 {print NR, $0}' "$file"

# Identify rows containing NA values and print total number
awk -F '\t' 'NR > 2 {
    for (i = 1; i <= NF; i++)
        if ($i == "NA") count++
}
END {
    print "Number of NA values:", count + 0
}' "$file"