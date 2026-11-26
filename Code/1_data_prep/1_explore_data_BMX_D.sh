#!/bin/bash

#code to explore the files for the formative

DATADIR='Data/'

cd ${DATADIR}/original

## 2.BMX_D.csv FILE
cat BMX_D.csv | head -n 20
#file is comma-separated, with the first row being column headers and the rest of the rows being data

#column -t -s',' BMX_D.csv | less -S
#file has row names also, corresponding to ID number from 1 onwards 

#number of participants 
tail -n +2 BMX_D.csv | wc -l #9950 rows excluding the header row

#number of columns 
awk -F',' 'NR==1{print NF; exit}' BMX_D.csv #28 column headers

#column headers
sed -n "1p" BMX_D.csv | column -t -s',' 

#first, let's convert this csv file to a tsv file 
tr ',' '\t' < BMX_D.csv > BMX_D.tsv

#check if there are any empty entries
awk -F '\t' 'NR > 1 {
        for (i = 1; i <= NF; i++)
            if ($i ~ /^[[:space:]]*$/) print "empty"
    }' BMX_D.tsv | wc -l
#0 - no empty entries

#check if there are any NA entries
awk -F '\t' 'NR > 1 {
        for (i = 1; i <= NF; i++)
            if ($i=="NA") print "NA"
    }' BMX_D.tsv | wc -l
#same check
grep -o "NA" BMX_D.tsv | wc -l
#both return 147548

#check if there are entire columns of NA values (starting at 2nd column as
#first column just contains ID number)
for column in {2..28}
do  
    count=$(cut -f "$column" BMX_D.tsv |
    grep -xc "NA")
    if [ "$count" -eq 9950 ] #9950 = nnumber of rows in dataset
    then 
        echo "Column $column contains $count NA values - IT IS A COLUMN FULL OF NAs"
    else
        echo "Column $column contains $count NA values"
    fi
done
#Column 9 contains purely NA values - BMIHEAD

#check if there are entire rows of NA values
#for row in {2..9950}
#do
    #count=$(sed -n "${row}p" BMX_D.tsv |
    #grep -o "NA" | wc -l)
    #if [ "$count" -ge 27 ] #27 = number of data columns as first column is participant number from 1 to 9950, >= 27 to allow for NA in participant ID also 
    #then 
        #echo "Row $row contains $count NA values - IT IS A ROW FULL OF NAs"
    #fi
#done
#the above code took far too long to run as sed reopens and rereads the file every time it is called
#so for each 9950 iteration and then executes 2 further functions, it also has to read each line 1 by 1 
#retrieve row 9,000, for example, it must read through the preceding 8,999 rows.
#whereas awk works in one exection - opens the file once, reads each row once and checks its 28 fields

#the code below is faster
awk -F '\t' '
    NR > 1 {
        count = 0
        for (i = 1; i <= NF; i++)
            if ($i == "NA") count++

        if (NF == count) {
            print "Row", NR, "contains only NA values"
            NA_rows++}
    }        
    END {
        if (NA_rows==0)
            print "No entirely NA rows found."
        else 
            print "Total number of entirely NA rows:", NA_rows}
    ' BMX_D.tsv
#No entirely NA rows found.
#Note, you reset count to 0 for each row so that it does not accumulate across rows

#OR, you can get the same result without a for loop, using gsub 
#(gsub is an awk function that substitutes values for others AND counts their instances
#so we can use it in this instance like grep to count the number of NA values on each row, without
#having to cycle through each column)
#awk -F '\t' '
    #NR > 1 {
        #count += gsub(/NA/, "NA", $0)
        #if (NF == count) {
            #print "Row", NR, "contains only NA values"
            #NA_rows++}
    #}        
    #END {
        #if (NA_rows==0)
            print "No entirely NA rows found."
        #else 
            print "Total number of entirely NA rows:", NA_rows}
    #' BMX_D.tsv


#Note, if we had 9950 columns instead, we would have to use awk for finding all NA columns 
#here count is an array with counts for each column
awk -F '\t' '
NR > 1 {
    for (i = 2; i <= NF; i++)
        if ($i == "NA")
            count[i]++
}
END {
    for (i = 2; i <= 28; i++)
        if (count[i] == 9950)
            print "Column", i, "contains", count[i]+0, "NA values - THIS COLUMN IS FULL OF NAs"
        else 
            print "Column", i, "contains", count[i]+0, "NA values"
}' BMX_D.tsv

