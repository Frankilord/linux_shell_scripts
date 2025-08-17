#!/bin/bash

# User Management Script
# Description: A comprehensive script for managing system users and groups
# Author: System Administrator
# Usage: ./user_management.sh

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_color() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Function to check if script is run as root
check_root() {
    if [[ $EUID -ne 0 ]]; then
        print_color $RED "This script must be run as root (use sudo)"
        exit 1
    fi
}

# Function to display menu
display_menu() {
    clear
    print_color $BLUE "================================"
    print_color $BLUE "    USER MANAGEMENT SCRIPT"
    print_color $BLUE "================================"
    echo
    echo "1. Add User"
    echo "2. Delete User"
    echo "3. Modify User"
    echo "4. Lock User Account"
    echo "5. Unlock User Account"
    echo "6. Change User Password"
    echo "7. List All Users"
    echo "8. User Information"
    echo "9. Add User to Group"
    echo "10. Remove User from Group"
    echo "11. Create Group"
    echo "12. Delete Group"
    echo "13. List All Groups"
    echo "14. Group Information"
    echo "15. Set User Shell"
    echo "16. Set User Home Directory"
    echo "17. Exit"
    echo
    print_color $YELLOW "Enter your choice (1-17): "
}

# Function to add user
add_user() {
    echo
    print_color $BLUE "=== ADD USER ==="
    read -p "Enter username: " username
    
    # Check if user already exists
    if id "$username" &>/dev/null; then
        print_color $RED "User '$username' already exists!"
        return 1
    fi
    
    read -p "Enter full name (optional): " fullname
    read -p "Create home directory? (y/n) [default: y]: " create_home
    create_home=${create_home:-y}
    
    read -p "Set shell (optional, default: /bin/bash): " user_shell
    user_shell=${user_shell:-/bin/bash}
    
    # Build useradd command
    cmd="useradd"
    
    if [[ $create_home == "y" || $create_home == "Y" ]]; then
        cmd+=" -m"
    fi
    
    if [[ -n $fullname ]]; then
        cmd+=" -c '$fullname'"
    fi
    
    cmd+=" -s $user_shell $username"
    
    # Execute command
    if eval $cmd; then
        print_color $GREEN "User '$username' created successfully!"
        read -p "Set password for user? (y/n) [default: y]: " set_pass
        set_pass=${set_pass:-y}
        
        if [[ $set_pass == "y" || $set_pass == "Y" ]]; then
            passwd "$username"
        fi
    else
        print_color $RED "Failed to create user '$username'"
    fi
}

# Function to delete user
delete_user() {
    echo
    print_color $BLUE "=== DELETE USER ==="
    read -p "Enter username to delete: " username
    
    # Check if user exists
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    print_color $YELLOW "WARNING: This will delete the user account!"
    read -p "Remove home directory and mail spool? (y/n) [default: n]: " remove_home
    remove_home=${remove_home:-n}
    
    read -p "Are you sure you want to delete user '$username'? (yes/no): " confirm
    
    if [[ $confirm == "yes" ]]; then
        cmd="userdel"
        if [[ $remove_home == "y" || $remove_home == "Y" ]]; then
            cmd+=" -r"
        fi
        cmd+=" $username"
        
        if eval $cmd; then
            print_color $GREEN "User '$username' deleted successfully!"
        else
            print_color $RED "Failed to delete user '$username'"
        fi
    else
        print_color $YELLOW "User deletion cancelled."
    fi
}

# Function to modify user
modify_user() {
    echo
    print_color $BLUE "=== MODIFY USER ==="
    read -p "Enter username to modify: " username
    
    # Check if user exists
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    echo "What would you like to modify?"
    echo "1. Username"
    echo "2. Full Name"
    echo "3. Home Directory"
    echo "4. Shell"
    echo "5. User ID"
    read -p "Enter choice (1-5): " mod_choice
    
    case $mod_choice in
        1)
            read -p "Enter new username: " new_username
            if usermod -l "$new_username" "$username"; then
                print_color $GREEN "Username changed successfully!"
            else
                print_color $RED "Failed to change username"
            fi
            ;;
        2)
            read -p "Enter new full name: " new_fullname
            if usermod -c "$new_fullname" "$username"; then
                print_color $GREEN "Full name changed successfully!"
            else
                print_color $RED "Failed to change full name"
            fi
            ;;
        3)
            read -p "Enter new home directory: " new_home
            if usermod -d "$new_home" "$username"; then
                print_color $GREEN "Home directory changed successfully!"
            else
                print_color $RED "Failed to change home directory"
            fi
            ;;
        4)
            read -p "Enter new shell: " new_shell
            if usermod -s "$new_shell" "$username"; then
                print_color $GREEN "Shell changed successfully!"
            else
                print_color $RED "Failed to change shell"
            fi
            ;;
        5)
            read -p "Enter new user ID: " new_uid
            if usermod -u "$new_uid" "$username"; then
                print_color $GREEN "User ID changed successfully!"
            else
                print_color $RED "Failed to change user ID"
            fi
            ;;
        *)
            print_color $RED "Invalid choice!"
            ;;
    esac
}

# Function to lock user account
lock_user() {
    echo
    print_color $BLUE "=== LOCK USER ACCOUNT ==="
    read -p "Enter username to lock: " username
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    if usermod -L "$username"; then
        print_color $GREEN "User '$username' locked successfully!"
    else
        print_color $RED "Failed to lock user '$username'"
    fi
}

# Function to unlock user account
unlock_user() {
    echo
    print_color $BLUE "=== UNLOCK USER ACCOUNT ==="
    read -p "Enter username to unlock: " username
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    if usermod -U "$username"; then
        print_color $GREEN "User '$username' unlocked successfully!"
    else
        print_color $RED "Failed to unlock user '$username'"
    fi
}

# Function to change user password
change_password() {
    echo
    print_color $BLUE "=== CHANGE USER PASSWORD ==="
    read -p "Enter username: " username
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    passwd "$username"
}

# Function to list all users
list_users() {
    echo
    print_color $BLUE "=== ALL SYSTEM USERS ==="
    echo "Username:UID:GID:Full Name:Home:Shell"
    print_color $YELLOW "----------------------------------------"
    cut -d: -f1,3,4,5,6,7 /etc/passwd | column -t -s:
}

# Function to show user information
user_info() {
    echo
    print_color $BLUE "=== USER INFORMATION ==="
    read -p "Enter username: " username
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    echo
    print_color $GREEN "User Details for: $username"
    print_color $YELLOW "=========================="
    
    # Get user info from /etc/passwd
    user_line=$(grep "^$username:" /etc/passwd)
    IFS=':' read -r u_name u_x u_uid u_gid u_gecos u_home u_shell <<< "$user_line"
    
    echo "Username: $u_name"
    echo "User ID: $u_uid"
    echo "Primary Group ID: $u_gid"
    echo "Full Name: $u_gecos"
    echo "Home Directory: $u_home"
    echo "Shell: $u_shell"
    
    # Show groups
    echo "Groups: $(groups $username | cut -d: -f2)"
    
    # Show account status
    passwd_status=$(passwd -S "$username" 2>/dev/null | awk '{print $2}')
    case $passwd_status in
        "P") echo "Account Status: Active (Password set)" ;;
        "L") echo "Account Status: Locked" ;;
        "NP") echo "Account Status: No password set" ;;
        *) echo "Account Status: Unknown" ;;
    esac
    
    # Last login info
    echo "Last Login: $(lastlog -u "$username" 2>/dev/null | tail -n 1 | awk '{$1=""; print $0}' | sed 's/^ *//')"
}

# Function to add user to group
add_user_to_group() {
    echo
    print_color $BLUE "=== ADD USER TO GROUP ==="
    read -p "Enter username: " username
    read -p "Enter group name: " groupname
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    if ! getent group "$groupname" &>/dev/null; then
        print_color $RED "Group '$groupname' does not exist!"
        return 1
    fi
    
    if usermod -a -G "$groupname" "$username"; then
        print_color $GREEN "User '$username' added to group '$groupname' successfully!"
    else
        print_color $RED "Failed to add user to group"
    fi
}

# Function to remove user from group
remove_user_from_group() {
    echo
    print_color $BLUE "=== REMOVE USER FROM GROUP ==="
    read -p "Enter username: " username
    read -p "Enter group name: " groupname
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    if ! getent group "$groupname" &>/dev/null; then
        print_color $RED "Group '$groupname' does not exist!"
        return 1
    fi
    
    if gpasswd -d "$username" "$groupname"; then
        print_color $GREEN "User '$username' removed from group '$groupname' successfully!"
    else
        print_color $RED "Failed to remove user from group"
    fi
}

# Function to create group
create_group() {
    echo
    print_color $BLUE "=== CREATE GROUP ==="
    read -p "Enter group name: " groupname
    
    if getent group "$groupname" &>/dev/null; then
        print_color $RED "Group '$groupname' already exists!"
        return 1
    fi
    
    read -p "Enter group ID (optional): " gid
    
    cmd="groupadd"
    if [[ -n $gid ]]; then
        cmd+=" -g $gid"
    fi
    cmd+=" $groupname"
    
    if eval $cmd; then
        print_color $GREEN "Group '$groupname' created successfully!"
    else
        print_color $RED "Failed to create group '$groupname'"
    fi
}

# Function to delete group
delete_group() {
    echo
    print_color $BLUE "=== DELETE GROUP ==="
    read -p "Enter group name to delete: " groupname
    
    if ! getent group "$groupname" &>/dev/null; then
        print_color $RED "Group '$groupname' does not exist!"
        return 1
    fi
    
    read -p "Are you sure you want to delete group '$groupname'? (yes/no): " confirm
    
    if [[ $confirm == "yes" ]]; then
        if groupdel "$groupname"; then
            print_color $GREEN "Group '$groupname' deleted successfully!"
        else
            print_color $RED "Failed to delete group '$groupname'"
        fi
    else
        print_color $YELLOW "Group deletion cancelled."
    fi
}

# Function to list all groups
list_groups() {
    echo
    print_color $BLUE "=== ALL SYSTEM GROUPS ==="
    echo "Group Name:GID:Members"
    print_color $YELLOW "---------------------"
    cut -d: -f1,3,4 /etc/group | column -t -s:
}

# Function to show group information
group_info() {
    echo
    print_color $BLUE "=== GROUP INFORMATION ==="
    read -p "Enter group name: " groupname
    
    if ! getent group "$groupname" &>/dev/null; then
        print_color $RED "Group '$groupname' does not exist!"
        return 1
    fi
    
    echo
    print_color $GREEN "Group Details for: $groupname"
    print_color $YELLOW "=========================="
    
    group_line=$(getent group "$groupname")
    IFS=':' read -r g_name g_x g_gid g_members <<< "$group_line"
    
    echo "Group Name: $g_name"
    echo "Group ID: $g_gid"
    echo "Members: ${g_members:-None}"
    
    # Show users with this as primary group
    echo "Primary group for users:"
    awk -F: -v gid="$g_gid" '$4 == gid {print $1}' /etc/passwd | tr '\n' ' '
    echo
}

# Function to set user shell
set_user_shell() {
    echo
    print_color $BLUE "=== SET USER SHELL ==="
    read -p "Enter username: " username
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    echo "Available shells:"
    cat /etc/shells
    echo
    read -p "Enter shell path: " shell_path
    
    if chsh -s "$shell_path" "$username"; then
        print_color $GREEN "Shell changed successfully for user '$username'!"
    else
        print_color $RED "Failed to change shell"
    fi
}

# Function to set user home directory
set_user_home() {
    echo
    print_color $BLUE "=== SET USER HOME DIRECTORY ==="
    read -p "Enter username: " username
    
    if ! id "$username" &>/dev/null; then
        print_color $RED "User '$username' does not exist!"
        return 1
    fi
    
    read -p "Enter new home directory path: " home_path
    read -p "Move existing files to new home? (y/n) [default: n]: " move_files
    move_files=${move_files:-n}
    
    cmd="usermod -d '$home_path'"
    if [[ $move_files == "y" || $move_files == "Y" ]]; then
        cmd+=" -m"
    fi
    cmd+=" '$username'"
    
    if eval $cmd; then
        print_color $GREEN "Home directory changed successfully for user '$username'!"
    else
        print_color $RED "Failed to change home directory"
    fi
}

# Main function
main() {
    check_root
    
    while true; do
        display_menu
        read choice
        
        case $choice in
            1) add_user ;;
            2) delete_user ;;
            3) modify_user ;;
            4) lock_user ;;
            5) unlock_user ;;
            6) change_password ;;
            7) list_users ;;
            8) user_info ;;
            9) add_user_to_group ;;
            10) remove_user_from_group ;;
            11) create_group ;;
            12) delete_group ;;
            13) list_groups ;;
            14) group_info ;;
            15) set_user_shell ;;
            16) set_user_home ;;
            17) 
                print_color $GREEN "Thank you for using the User Management Script!"
                exit 0
                ;;
            *)
                print_color $RED "Invalid choice! Please select 1-17."
                ;;
        esac
        
        echo
        read -p "Press Enter to continue..."
    done
}

# Run the main function
main