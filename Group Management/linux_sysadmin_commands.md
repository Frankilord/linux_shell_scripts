# Linux System Administrator Commands Reference

## Essential Commands

This reference covers the core Linux user and group management commands with practical examples from real-world scenarios.

---

## User Management Commands

### `useradd` - Add New User

**Basic Syntax:** `useradd [options] username`

**Common Options:**

- `-m` : Create home directory
- `-s` : Set shell
- `-c` : Set full name/comment
- `-d` : Set home directory path
- `-g` : Set primary group
- `-G` : Set additional groups
- `-u` : Set user ID

**Examples:**

```bash
# Create basic user with home directory
useradd -m john

# Create user with custom shell and full name
useradd -m -s /bin/bash -c "John Doe" john

# Create user with specific UID and home directory
useradd -m -u 1050 -d /home/johnsmith -s /bin/bash john

# Create user and add to additional groups
useradd -m -G sudo,developers,docker john
```

### `userdel` - Delete User

**Basic Syntax:** `userdel [options] username`

**Common Options:**

- `-r` : Remove home directory and mail spool
- `-f` : Force deletion (even if user is logged in)

**Examples:**

```bash
# Delete user (keep home directory)
userdel john

# Delete user and remove home directory
userdel -r john

# Force delete user even if logged in
userdel -f john
```

### `usermod` - Modify User Account

**Basic Syntax:** `usermod [options] username`

**Common Options:**

- `-l` : Change username
- `-c` : Change full name/comment
- `-d` : Change home directory
- `-m` : Move home directory contents
- `-s` : Change shell
- `-g` : Change primary group
- `-G` : Set additional groups
- `-a` : Append to groups (use with -G)
- `-L` : Lock account
- `-U` : Unlock account
- `-u` : Change user ID

**Examples:**

```bash
# Change username
usermod -l johnsmith john

# Change full name
usermod -c "John Smith" john

# Change home directory and move files
usermod -d /home/johnsmith -m john

# Change shell
usermod -s /bin/zsh john

# Add user to additional groups (append)
usermod -a -G sudo,docker john

# Lock user account
usermod -L john

# Unlock user account
usermod -U john

# Change user ID
usermod -u 1100 john
```

### `passwd` - Manage Passwords

**Basic Syntax:** `passwd [options] [username]`

**Common Options:**

- `-l` : Lock password
- `-u` : Unlock password
- `-d` : Delete password
- `-S` : Show password status

**Examples:**

```bash
# Change current user's password
passwd

# Change another user's password (as root)
passwd john

# Lock user password
passwd -l john

# Unlock user password
passwd -u john

# Show password status
passwd -S john

# Delete user password (passwordless login)
passwd -d john
```

---

## Group Management Commands

### `groupadd` - Add New Group

**Basic Syntax:** `groupadd [options] groupname`

**Common Options:**

- `-g` : Set group ID
- `-r` : Create system group

**Examples:**

```bash
# Create basic group
groupadd developers

# Create group with specific GID
groupadd -g 2000 developers

# Create system group
groupadd -r systemservice
```

### `groupdel` - Delete Group

**Basic Syntax:** `groupdel groupname`

**Examples:**

```bash
# Delete group
groupdel developers

# Note: Cannot delete if it's a user's primary group
```

### `groupmod` - Modify Group

**Basic Syntax:** `groupmod [options] groupname`

**Common Options:**

- `-n` : Change group name
- `-g` : Change group ID

**Examples:**

```bash
# Change group name
groupmod -n newdevelopers developers

# Change group ID
groupmod -g 2100 developers
```

### `gpasswd` - Group Password and Membership

**Basic Syntax:** `gpasswd [options] group`

**Common Options:**

- `-a` : Add user to group
- `-d` : Remove user from group
- `-A` : Set group administrators

**Examples:**

```bash
# Add user to group
gpasswd -a john developers

# Remove user from group
gpasswd -d john developers

# Set group administrators
gpasswd -A admin1,admin2 developers
```

---

## Information and Query Commands

### `id` - Show User and Group IDs

**Examples:**

```bash
# Show current user info
id

# Show specific user info
id john

# Show only user ID
id -u john

# Show only group ID
id -g john

# Show all group IDs
id -G john
```

### `whoami` - Show Current Username

**Examples:**

```bash
# Show current username
whoami
```

### `groups` - Show User Groups

**Examples:**

```bash
# Show current user's groups
groups

# Show specific user's groups
groups john
```

### `getent` - Get Entries from Databases

**Examples:**

```bash
# Get user info from passwd database
getent passwd john

# Get group info from group database
getent group developers

# List all users
getent passwd

# List all groups
getent group
```

---

## Shell and Environment Commands

### `chsh` - Change Shell

**Examples:**

```bash
# Change current user's shell
chsh

# Change specific user's shell
chsh -s /bin/zsh john

# List available shells
chsh -l
```

### `chfn` - Change Finger Information

**Examples:**

```bash
# Change current user's full name
chfn

# Change specific user's info
chfn john
```

---

## Privilege and Security Commands

### `su` - Switch User

**Examples:**

```bash
# Switch to root
su

# Switch to specific user
su john

# Switch and load user's environment
su - john

# Execute single command as user
su -c "ls /root" root
```

### `sudo` - Execute as Another User

**Examples:**

```bash
# Execute command as root
sudo ls /root

# Switch to root shell
sudo -i

# Execute command as specific user
sudo -u john ls /home/john

# Edit sudoers file safely
visudo
```

---

## System Information Commands

### `lastlog` - Show Last Logins

**Examples:**

```bash
# Show all users' last login
lastlog

# Show specific user's last login
lastlog -u john

# Show last logins in specific time frame
lastlog -t 30
```

### `w` and `who` - Show Logged in Users

**Examples:**

```bash
# Show who is logged in (detailed)
w

# Show who is logged in (simple)
who

# Show current user only
whoami
```

---

## Important System Files

### Key Files You Should Know

```bash
# User account information
/etc/passwd

# Encrypted passwords and account info
/etc/shadow

# Group information
/etc/group

# Encrypted group passwords
/etc/gshadow

# Sudo configuration
/etc/sudoers

# Available shells
/etc/shells

# Login defaults
/etc/default/useradd

# Password policies
/etc/login.defs
```

### Reading System Files

**Examples:**

```bash
# View user accounts
cat /etc/passwd

# Search for specific user
grep john /etc/passwd

# View group information
cat /etc/group

# View available shells
cat /etc/shells

# Check sudo configuration (use visudo to edit)
sudo cat /etc/sudoers
```

---

## Quick Reference Commands

### One-Liners You Should Know

```bash
# List all users
cut -d: -f1 /etc/passwd

# List all groups
cut -d: -f1 /etc/group

# Find users with UID >= 1000 (regular users)
awk -F: '$3>=1000 {print $1}' /etc/passwd

# Find users with no password
awk -F: '$2=="" {print $1}' /etc/shadow

# Show users and their shells
awk -F: '{print $1 " " $7}' /etc/passwd

# Count total users
wc -l /etc/passwd

# Show group members
grep groupname /etc/group

# Find which groups a user belongs to
groups username

# Check if user exists
id username &>/dev/null && echo "exists" || echo "not found"
```

---

## Memory Tips

### Command Patterns

- **add** = create (useradd, groupadd)
- **del** = delete (userdel, groupdel)
- **mod** = modify (usermod, groupmod)

### Common Flags

- **-m** = make/move (home directory)
- **-s** = shell
- **-c** = comment/full name
- **-g** = group (primary)
- **-G** = Groups (additional)
- **-a** = append (don't replace)
- **-r** = remove/recursive OR system account

### Practice Scenarios

1. **New Employee**: `useradd -m -s /bin/bash -c "John Doe" -G sudo john`
2. **Departing Employee**: `usermod -L john` then later `userdel -r john`
3. **Project Team**: `groupadd project1` then `gpasswd -a user1 project1`
4. **Shell Change**: `usermod -s /bin/zsh john`
5. **Home Move**: `usermod -d /new/home -m john`

---

## Best Practices

1. **Always backup** before making changes to system accounts
2. **Test in development** environment first
3. **Use `visudo`** for sudoers file changes
4. **Check dependencies** before deleting users/groups
5. **Document changes** in your system logs
6. **Verify changes** with `id`, `groups`, and `getent` commands

Remember: These commands are your daily tools. The more you use them, the more natural they become!
