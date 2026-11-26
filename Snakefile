# -*- mode: snakemake -*-
#import glob
#import re

#to track all files
#accel_files = glob.glob("Data/original/accel/accel-*.txt")
#ACC_PID = [int(re.search(r"accel-(\d+)\.txt", f).group(1)) for f in accel_files]

ACC_PID = [31128, 31129, 31131, 31132, 31133, 31134, 31137]

rule all:
    "The default rule"
    input:
        "logs/1_explore_data_BMX_D.log",
        "logs/2_explore_data_accel.log",
        "logs/3_data_fix_accel.log",
        "logs/4_list_accel_ids.log",
        "logs/5_generate_sample.log",
        "logs/6_demo_data_prep.log",
        "Data/derived/sample.csv",
        "Data/derived/body_measurements.csv"


## Step 1: Checking the data files and making sure they are in a standard file format
# Check the body measures data:
rule check_BMX_data:
    "Check the original BMX_D data"
    input:
        data = "Data/original/BMX_D.csv",
        script = "Code/simple/1-data-check-bm.sh"
    output:
        "logs/1_explore_data_BMX_D.log"
    shell: """
        mkdir -p logs
        bash {input.script} > {output} 
    """

# Check the accelerometer data:
rule check_accel_data:  #using solutions "2-data-check-accel.sh" as simpler than my script
    "Check the original accel data"
    input:
        "logs/1_explore_data_BMX_D.log",
        data = expand("Data/original/accel/accel-{pid}.txt", pid=ACC_PID),
        script = "Code/simple/2-data-check-accel.sh"
    output:
        "logs/2_explore_data_accel.log"
    shell: """
        mkdir -p logs
        bash {input.script} > {output}
    """

# Fix the accelerometer data:
rule fix_accel_data:
    input:
        "logs/2_explore_data_accel.log",
        data = expand("Data/original/accel/accel-{pid}.txt", pid=ACC_PID),
        script = "Code/simple/3-data-fix-accel.sh"
    output:
        expand("Data/derived/accel/accel-{pid}.txt", pid=ACC_PID),
        log = "logs/3_data_fix_accel.log"
    shell:
        """
        bash {input.script} > {output.log}
        """



## Step 2: Generating a sample file

# Our sample file contains an binary variable that indicates whether a participant is in our sample versus not in our sample.
# A participant is included in our sample if they have accelerometer data and a BMI value.

# First we create a list of participant IDs for those with an accelerometer file:

# Create a list of participant IDs with accelerometer data:
rule make_pid_list:
    input:
        "logs/3_data_fix_accel.log",
        data = expand("Data/derived/accel/accel-{pid}.txt", pid=ACC_PID),
        script = "Code/simple/4-list-accel-ids.sh"
    output:
        data = "Data/derived/accel/pids-with-accel.txt",
        log = "logs/4_list_accel_ids.log"
    shell:
        """
        bash {input.script} > {output.log}
        """


# Generate a sample file:
rule make_sample:
    input:
        "logs/1_explore_data_BMX_D.log",
        pids = "Data/derived/accel/pids-with-accel.txt",
        data = "Data/original/BMX_D.csv",
        script = "Code/simple/5-generate-sample.R"
    output:
        data = "Data/derived/sample.csv",
        log = "logs/5_generate_sample.log"
    shell:
        """
        Rscript {input.script} > {output.log}
        """


## Step 3: Preparing and merging the demographics data

# It also merges in the sample file prepared previously and saves the combined body_measurements.csv file to the derived data directory.
# Variable names are standardised to lower snake case

rule merge_data:
    input:
        demo = "Data/original/DEMO_D.XPT",
        bmx = "Data/original/BMX_D.csv",
        sample = "Data/derived/sample.csv",
        script = "Code/simple/6-demo-data-prep.R"
    output:
        data = "Data/derived/body_measurements.csv",
        log = "logs/6_demo_data_prep.log"
    shell:
        """
        Rscript {input.script} > {output.log} 
        """









#note, mdkir -p not needed for logs in any ruleas snakemake automatically creates parent directories for output files if they do not exist
#if logs file was not delcared as an output then you would need to create it 


#IF YOU WANTED TO CREATE ONE JOB PER ACCEL FILE:

# We could run with ACC_PID as above, or to keep things simpler, we could hard-code a small list of participant IDs instead of reading in every participant ID from the filenames as above
# This will mean that changes in files outside the specified list will be ignored 

# ACC_PID = [31128, 31129, 31131, 31132, 31133, 31134, 31137]

#Then, you would need to change the check_accel_data rule for the check_accel_data_per_file rule below
#and also rule all
#and also ensure your bash script took in the file name as an argument with $file in the script 
#(hence why we created the 2_explore_data_accel_per_file.sh script))

#rule all:
    #"The default rule"
    #input:
        #"logs/1_explore_data_BMX_D.log",
        #expand("logs/2_explore_data_accel-{pid}.log", pid=ACC_PID)

#rule check_accel_data_per_file:
    #"Check the original accel data per file"
    #input:
        #data = "Data/original/accel/accel-{pid}.txt",
        #script = "Code/1_data_prep/2_explore_data_accel_per_file.sh"
    #output:
        #"logs/2_explore_data_accel-{pid}.log"
    #shell: """
        #bash {input.script} {input.data} > {output}
    #"""