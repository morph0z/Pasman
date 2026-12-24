#!/bin/bash

Version=1.0.0
Author="Jamal Awojide"

#constants
CONFIG_DIR=~/.config/pasman_conf.json
DEFAULT_SAVE_DIR=~/Documents/pasman/pasman_save.json
DEFAULT_PAR_SAVE_DIR=~/Documents/pasman/
TEMP_FILE_PATH=/tmp/pas_man_temp.txt

#REPLACE BEFORE SCRIPT USAGE
master_password='temp_pass'


#can change, one might even say.. variable

save_dir="$DEFAULT_SAVE_DIR"
if [[ ! -e $save_dir ]]; then
    if [[ ! -e $DEFAULT_PAR_SAVE_DIR ]]; then mkdir $DEFAULT_PAR_SAVE_DIR; fi
fi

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

print_help () {
    proper_usage=$1

    echo -e pasman $Version: A password manager that stores passwords locally
    echo -e $Author "<I'm not putting my email here.>"
    echo -e 
    echo -e "$UWhite"Usage:"$Color_Off" pasman '[ARGUMENTS]...'
    echo -e 
    echo -e "$UWhite"Arguments:"$Color_Off"
    echo -e " -h"
    echo -e "   Show this help information."
    echo -e " -p <PASSWORD NAME>"
    echo -e "   Save a new password."
    echo -e " -l"
    echo -e "   List out all the password names currently saved, and their indices."
    echo -e " -c"
    echo -e "   Display the path of the config file, and the path of the saves file."
    echo -e " -d <PATH>"
    echo -e "   Set the path of the password json list."
    echo -e " -g"
    echo -e "   Generate a random strong password."
    #echo -e "       ╰>CUSTOMIZE: [possible to combine without spaces]"
    #echo -e "       ╰>Add a: for lowercase alphabet characters."
    #echo -e "       ╰>Add A: for uppercase alphabet characters."
    #echo -e "       ╰>Add *: for special characters."
    #echo -e "       ╰>Add 1: for number characters."
    echo -e " -u <INDEX>"
    echo -e "   Set the link for the passwords site."
    echo -e " -v <INDEX>"
    echo -e "   View the password at that index."
    echo -e " -r <INDEX>"
    echo -e "   Deletes the password at that index."

    if $proper_usage; then exit 0
    else exit 1; fi
}

update_conf_json () {
    TEMP_FILE_PATH=/tmp/pas_man_temp.txt

    echo "$(jq \
    --arg jq_loc "$save_dir"\
    '.saveLocation = $jq_loc' $CONFIG_DIR)" > "$TEMP_FILE_PATH"

    cat "$TEMP_FILE_PATH" > "$CONFIG_DIR"
    rm "$TEMP_FILE_PATH"
}

save_passwords () {

    name=$1
    password=$2

    #encryption and stuff https://pavelespinal.com/linux/bash/how-to-encrypt-and-decrypt-text-in-bash/
    password="$(echo -n "$password" | openssl enc -aes128 -pbkdf2 -a -e -k $master_password)"

    if [[ ! -e "$save_dir" && "$save_dir" != "$DEFAULT_SAVE_DIR" ]]; then 
        echo -e "\nPasman: Path doesn't exist; using to default path."
        save_dir="$DEFAULT_SAVE_DIR"
    elif [[ ! -e "$save_dir" ]]; then 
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
    ]' "$save_dir")" > "$TEMP_FILE_PATH"

    cat "$TEMP_FILE_PATH" > "$save_dir"
    rm "$TEMP_FILE_PATH"
}

delete_password () {

    declare -i index=$1
    check="$(jq --arg jq_i "$index" '.passwords[$jq_i|tonumber]' "$save_dir")"

    if [[ $check != 'null' ]]; then

        pass_name="$(jq --arg jq_i "$index"\
        '.passwords[$jq_i|tonumber].name' "$save_dir")"

        echo "$(jq \
        --arg jq_i "$index"\
        'del(.passwords[$jq_i|tonumber])'\
        "$save_dir")" > "$TEMP_FILE_PATH"

        cat "$TEMP_FILE_PATH" > "$save_dir"
        rm "$TEMP_FILE_PATH"

        echo Deleted: $pass_name 
    else echo -e "\nPasman: Index doesn't exist."; exit 1; fi
}

save_passwords_link () {
    index=$1
    check="$(jq --arg jq_i "$index" '.passwords[$jq_i|tonumber]' "$save_dir")"
    if [[ $check != 'null' ]]; then

        pass_name="$(jq --arg jq_i "$index"\
        '.passwords[$jq_i|tonumber].name' "$save_dir")"

        read -p "Link to $pass_name: " link

        echo "$(jq \
        --arg jq_i "$index"\
        --arg jq_link "$link"\
        '.passwords[$jq_i|tonumber] += {"link": $jq_link}'\
        "$save_dir")" > "$TEMP_FILE_PATH"

        cat "$TEMP_FILE_PATH" > "$save_dir"
        rm "$TEMP_FILE_PATH"
    else echo -e "\nPasman: Index doesn't exist."; exit 1; fi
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
}

random_password=''
generate_password () {
    customization=$1

    declare -i number_of_char=12

    #if [[ -z $customization ]]; then

    for ((add_char_i=0; add_char_i<=$number_of_char; add_char_i++)); do
        declare -i rand_char_i=$(($RANDOM%(1-91+1)+1))
        case $rand_char_i in
            #lowercase letters
                1)random_password+='a';;
                2)random_password+='b';;
                3)random_password+='c';;
                4)random_password+='d';;
                5)random_password+='e';;
                6)random_password+='f';;
                7)random_password+='g';;
                8)random_password+='h';;
                9)random_password+='i';;
                10)random_password+='j';;
                11)random_password+='k';;
                12)random_password+='l';;
                13)random_password+='m';;
                14)random_password+='n';;
                15)random_password+='o';;
                16)random_password+='p';;
                17)random_password+='q';;
                18)random_password+='r';;
                19)random_password+='s';;
                20)random_password+='t';;
                21)random_password+='u';;
                22)random_password+='v';;
                23)random_password+='w';;
                24)random_password+='x';;
                25)random_password+='y';;
                26)random_password+='z';;
            
            #uppercase letters
                27)random_password+='A';;
                28)random_password+='B';;
                29)random_password+='C';;
                30)random_password+='D';;
                31)random_password+='E';;
                32)random_password+='F';;
                33)random_password+='G';;
                34)random_password+='H';;
                35)random_password+='I';;
                36)random_password+='J';;
                37)random_password+='K';;
                38)random_password+='L';;
                39)random_password+='M';;
                40)random_password+='N';;
                41)random_password+='O';;
                42)random_password+='P';;
                43)random_password+='Q';;
                44)random_password+='R';;
                45)random_password+='S';;
                46)random_password+='T';;
                47)random_password+='U';;
                48)random_password+='V';;
                49)random_password+='W';;
                50)random_password+='X';;
                51)random_password+='Y';;
                52)random_password+='Z';;

            #numbers
                53)random_password+='1';;
                54)random_password+='2';;
                55)random_password+='3';;
                56)random_password+='4';;
                57)random_password+='5';;
                58)random_password+='6';;
                59)random_password+='7';;
                60)random_password+='8';;
                61)random_password+='9';;
                62)random_password+='0';;

            #special chars
                63)random_password+='`';;
                64)random_password+='~';;
                65)random_password+='!';;
                66)random_password+='@';;
                67)random_password+='#';;
                68)random_password+='$';;
                69)random_password+='%';;
                70)random_password+='^';;
                71)random_password+='&';;
                72)random_password+='*';;
                73)random_password+='(';;
                74)random_password+=')';;
                75)random_password+='-';;
                76)random_password+='_';;
                77)random_password+='+';;
                78)random_password+='=';;
                79)random_password+='{';;
                80)random_password+='[';;
                81)random_password+='}';;
                82)random_password+=']';;
                83)random_password+='\';;
                84)random_password+=';';;
                85)random_password+=':';;
                86)random_password+='<';;
                87)random_password+=',';;
                88)random_password+='.';;
                89)random_password+='>';;
                90)random_password+='/';;
                91)random_password+='?';;
        esac
    done 

    #else
    #    declare -i amount_of_chars=${#customization}

    #    lower_chars=false
    #    upper_chars=false
    #    num_chars=false
    #    special_chars=false

        #for ((char_i=0; char_i<=$amount_of_chars; char_i++)); do
        #    char="${customization:char_i:1}"
        #    if [[ $char == 'a' ]]; then lower_chars=true; fi
        #    if [[ $char == 'A' ]]; then upper_chars=true; fi
        #    if [[ $char == '*' ]]; then special_chars=true; fi
        #    if [[ $char == '1' ]]; then num_chars=true; fi
        #done
    #fi
}

view_password () {
    index=$1

    password=''
    viewing=""

    check="$(jq --arg jq_i "$index" '.passwords[$jq_i|tonumber]' "$save_dir")"
    if [[ $check != 'null' ]]; then
        password=$(jq --arg jq_i "$index" '.passwords[$jq_i|tonumber].password' "$save_dir")
        password="$(echo "$password" | tr -d '"')"
        password="$(echo "$password" | openssl enc -aes128 -pbkdf2 -a -d -k $master_password)"

        name=$(jq --arg jq_i "$index" '.passwords[$jq_i|tonumber].name' "$save_dir")
        name="$(echo "$name" | tr -d '"')"

        viewing+="$name: $password "

        check_link=$(jq --arg jq_i "$index" '.passwords[$jq_i|tonumber].link' "$save_dir")
        check_link="$(echo "$check_link" | tr -d '"')"
        if [[ $check_link != 'null' ]]; then
            link=$(jq --arg jq_i "$index" '.passwords[$jq_i|tonumber].link' "$save_dir")
            link="$(echo "$link" | tr -d '"')"

            viewing+="| url: $UCyan$link$Color_Off"
        fi
    fi

    echo -e "$UWhite"$name:"$Color_Off"
    echo -e ╭─────────────────────────
    echo -e │
    echo -e │ "$viewing"
    echo -e │
    echo -e ╰──────	
}

has_args=false

get_conf_json_data
if [[ -f $saved_save_dir ]]; then save_dir=$saved_save_dir; fi

#":" after a letter means letter has extra arg
while getopts 'hclgv:rd:p:u:' flag; do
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

        #list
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

        #gen password
        g)
            generate_password "${OPTARG}"
            echo
            echo -e "$UWhite"Generated Password:"$Color_Off"
            echo -e ╭─────────────────────────
            echo -e │
            echo -e │ "$Color_Off" $random_password "$Color_Off"
            echo -e │
            echo -e ╰──────	
        ;;

        #remove password
        r)
            password_index="${OPTARG}"
            delete_password $password_index
        ;;

        #view password
        v)
            declare -i password_index="${OPTARG}"
            view_password $password_index
        ;;

        #set save dir
        d)dir_arg="${OPTARG}";;

        #set link of password
        u)
            password_index="${OPTARG}"
            save_passwords_link $password_index
        ;;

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
        exit 1; fi
fi

if [[ ! -z $password_name ]]; then 
    read -sp "Password for $password_name: " password
    save_passwords "$password_name" "$password"; fi

if ! $has_args; then print_help false; fi

update_conf_json
