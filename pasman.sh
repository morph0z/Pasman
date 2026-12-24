#!/bin/bash

Version=1.0.0
Author="Jamal Awojide"

#constants
CONFIG_DIR=~/.config/pasman_conf.json
DEFAULT_SAVE_DIR=~/Documents/pasman/pasman_save.json

#can change, one might even say.. variable
save_dir="$DEFAULT_SAVE_DIR"

if [[ ! -f $save_dir ]]; then mkdir $save_dir; fi

init_json='{"saveLocation":null}'
if [[ ! -e "$CONFIG_DIR" ]]; then touch "$CONFIG_DIR"; echo "$init_json" > "$CONFIG_DIR"; fi

#had no idea there were these many formating options https://stackoverflow.com/users/lissy93
Color_Off='\033[0m'       # Text Reset

# Regular Colors
    Black='\033[0;30m'        # Black
    Red='\033[0;31m'          # Red
    Green='\033[0;32m'        # Green
    Yellow='\033[0;33m'       # Yellow
    Blue='\033[0;34m'         # Blue
    Purple='\033[0;35m'       # Purple
    Cyan='\033[0;36m'         # Cyan
    White='\033[0;37m'        # White

# Bold
    BBlack='\033[1;30m'       # Black
    BRed='\033[1;31m'         # Red
    BGreen='\033[1;32m'       # Green
    BYellow='\033[1;33m'      # Yellow
    BBlue='\033[1;34m'        # Blue
    BPurple='\033[1;35m'      # Purple
    BCyan='\033[1;36m'        # Cyan
    BWhite='\033[1;37m'       # White

# Underline
    UBlack='\033[4;30m'       # Black
    URed='\033[4;31m'         # Red
    UGreen='\033[4;32m'       # Green
    UYellow='\033[4;33m'      # Yellow
    UBlue='\033[4;34m'        # Blue
    UPurple='\033[4;35m'      # Purple
    UCyan='\033[4;36m'        # Cyan
    UWhite='\033[4;37m'       # White

# Background
    On_Black='\033[40m'       # Black
    On_Red='\033[41m'         # Red
    On_Green='\033[42m'       # Green
    On_Yellow='\033[43m'      # Yellow
    On_Blue='\033[44m'        # Blue
    On_Purple='\033[45m'      # Purple
    On_Cyan='\033[46m'        # Cyan
    On_White='\033[47m'       # White

# High Intensity
    IBlack='\033[0;90m'       # Black
    IRed='\033[0;91m'         # Red
    IGreen='\033[0;92m'       # Green
    IYellow='\033[0;93m'      # Yellow
    IBlue='\033[0;94m'        # Blue
    IPurple='\033[0;95m'      # Purple
    ICyan='\033[0;96m'        # Cyan
    IWhite='\033[0;97m'       # White

# Bold High Intensity
    BIBlack='\033[1;90m'      # Black
    BIRed='\033[1;91m'        # Red
    BIGreen='\033[1;92m'      # Green
    BIYellow='\033[1;93m'     # Yellow
    BIBlue='\033[1;94m'       # Blue
    BIPurple='\033[1;95m'     # Purple
    BICyan='\033[1;96m'       # Cyan
    BIWhite='\033[1;97m'      # White

# High Intensity backgrounds
    On_IBlack='\033[0;100m'   # Black
    On_IRed='\033[0;101m'     # Red
    On_IGreen='\033[0;102m'   # Green
    On_IYellow='\033[0;103m'  # Yellow
    On_IBlue='\033[0;104m'    # Blue
    On_IPurple='\033[0;105m'  # Purple
    On_ICyan='\033[0;106m'    # Cyan
    On_IWhite='\033[0;107m'   # White


#

#true used correctly
#false used correctly
print_help () {
    proper_usage=$1

    echo -e pasman $Version: A password manager that stores passwords locally
    echo -e $Author "<I'm not putting my email here.>"
    echo -e 
    echo -e "$UWhite"Usage:"$Color_Off" pasman '[OPTIONS]...'
    echo -e 
    echo -e "$UWhite"Arguments:"$Color_Off"
    echo -e "-p <PASSWORD NAME>"
    echo -e "   Save a new password."
    echo -e "-c"
    echo -e "   Display the path of the config file, and the path of the saves file."
    echo -e "-g"
    echo -e "   Display a list of all the password names in the current save location."

    if $proper_usage; then exit 0
    else exit 1; fi
}

update_conf_json () {
    temp_file_path=/tmp/pas_man_temp.txt

    echo "$(jq \
    --arg jq_loc "$save_dir"\
    '.saveLocation = $jq_loc' $CONFIG_DIR)" > "$temp_file_path"

    cat "$temp_file_path" > "$CONFIG_DIR"
    rm "$temp_file_path"
}

save_passwords () {

    name=$1
    password=$2

    #encryption and stuff

    temp_file_path=/tmp/pas_man_temp.txt

    parent_dir="$(dirname -- "$(realpath -- "$save_dir")")"
    if [[ ! -d "$save_dir" ]]; then 
        echo -e "\nPasman: Path doesn't exist; using to default path."
        save_dir="$DEFAULT_SAVE_DIR"; fi

    if [[ ! -e "$save_dir" ]]; then 
        touch "$save_dir"; init_json='{"passwords":[]}'
        echo "$init_json" > "$save_dir"; fi

    echo "$(jq \
    --arg jq_pass_name "$name"\
    --arg jq_password "$password"\
    '.passwords += [
        {
            "name": $jq_pass_name,
            "password": $jq_password
        }
    ]' "$save_dir")" > "$temp_file_path"

    cat "$temp_file_path" > "$save_dir"
    rm "$temp_file_path"
}

get_conf_json_data () {
    saved_save_dir="$(jq '.saveLocation' $CONFIG_DIR)"
    saved_save_dir="$(echo "$saved_save_dir" | tr -d '"')"
    save_dir="$saved_save_dir"


    parent_dir="$(dirname -- "$(realpath -- "$save_dir")")"
    if [[ ! -d "$save_dir" ]]; then return 1; fi
}

get_save_json_data () {
    password_name_list=()
    declare -i num_of_passwords=$(jq '.passwords|length' "$save_dir")

    for ((i=0; i<$num_of_passwords; i++)); do
        element=$(jq --arg jq_i "$i" '.passwords[$jq_i|tonumber].name' "$save_dir")
        element="$(echo "$element" | tr -d '"')"

        password_name_list+=("$element")
    done
    return 0
}
#New password save: password input, name 
#generate random password
#logout session
#link index to site
#add index to folder 

#Rec password ----
#export as spread sheet
#remove password of index
#see password of index


has_args=false

get_conf_json_data
if [[ -f $saved_save_dir ]]; then save_dir=$saved_save_dir; fi

#":" after a letter means letter has extra arg
while getopts 'hclgd:p:' flag; do
    case "${flag}" in
        #help
        h)print_help true;;

        #config location
        c)
            echo
            echo -e "$UWhite"Paths:"$Color_Off"
            echo -e ╭─────────────────────────
            echo -e │
            echo -e │ "$UWhite""Config""$Color_Off" "─>" $CONFIG_DIR
            echo -e │ 
            echo -e │ "$UWhite""Save""$Color_Off" "─>" $save_dir
            echo -e │
            echo -e ╰──────	
        ;;

        l)
            echo ╭─────────────────────────
            echo │
            get_save_json_data
            for index in ${!password_name_list[@]}; do
                if [[ $(( $index % 2)) -eq 1 ]]; then echo -e "│ $UWhite""[$index]""$Color_Off"" "  "$UWhite""${password_name_list[index]}""$Color_Off"
                else echo -e "│ [$index]"" "  "${password_name_list[index]}"; fi
                echo │
            done
            echo ╰──────	
        ;;

        g)

        ;;

        #set save dir
        d)dir_arg="${OPTARG}";;

        #save password
        p)password_name="${OPTARG}";;

        #wrong inp help
        *)print_help false;;
    esac

    has_args=true
done

if [[ ! -z $dir_arg ]]; then 
    if [[ -d $dir_arg ]]; then 
        save_dir=$dir_arg/pasman_save.json
        update_conf_json
        exit 0
    else 
        save_dir="$DEFAULT_SAVE_DIR"
        update_conf_json
        exit 1
    fi
fi


if [[ ! -z $password_name ]]; then 
    read -sp "Password for $password_name: " password
    save_passwords "$password_name" "$password"
fi

if ! $has_args; then print_help false; fi

update_conf_json
#echo -e "\n$password"
