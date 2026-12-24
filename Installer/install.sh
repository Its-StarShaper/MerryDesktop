# This script is known to work on Arch Linux!
# (yes StarShaper uses arch btw she abanddoned Windows long time ago <3)
# Uncomment the commands you need.
# I'm a bit lazy lol I dont wanna make distro-checking logic and all that stuff
# I trust you can find your own distro :>
# Also those scripts only work in bash. We don't have an official Fish installer :(

# All distros (LEAVE THIS ALONE)
# --------------------------------------
echo --------------------------------------
echo       MerryDesktop Installer  
echo --------------------------------------
cat ./../credits.txt
echo --------------------------------------
echo Here we will test sudo.
echo You must be an administrator or have permission from one.
echo You will get a sudo prompt.
sudo echo sudo worked!
echo Continuing to Distro-specific instructions...
# --------------------------------------

# Arch Linux section
sudo bash ./archbtw.sh

# Debian/Ubuntu/Mint section
# sudo bash ./debian.sh

# Fedora section
# sudo bash ./fedora.sh

# --------------------------------------
# |              WARNING               |
# --------------------------------------
#  DO NOT TOUCH THE SECTION BELOW.
#  THIS WORKS FOR ANY DISTRO, SO THERE USUALLY IS NO NEED TO TOUCH THIS.
#  YOU CAN BREAK THE INSTALLER IF YOU MODIFY THIS.
#  THIS SCRIPT DOES NOT WORK WELL WITH TERMUX. WHY ARE YOU USING ANDROID INSTEAD OF REAL LINUX.

CURRENTUSER=$(whoami)
INSTALLDIR="/opt/merrydesktop"

echo --------------------------------------
echo Backing up files..
echo --------------------------------------

mv ~/.config/hypr ~/.config/hypr.backup
echo Backed up Hyprland config!

mv ~/.config/quickshell ~/.config/quickshell.backup
echo Backed up Quickshell config!

mv ~/.config/fastfetch ~/.config/fastfetch.backup
echo Backed up Fastfetch config!

echo --------------------------------------
echo Finished backing up files!
echo --------------------------------------
echo          Please wait!    
echo --------------------------------------
echo Installing MerryDesktop..
echo --------------------------------------
sudo mkdir $INSTALLDIR
echo Created root directory: $INSTALLDIR

sudo mkdir $INSTALLDIR/hypr
echo Created Hyprland directory: $INSTALLDIR/hypr

sudo mv ./../Hyprland/ $INSTALLDIR/hypr
echo Moved Hyprland files to directory: $INSTALLDIR/hypr

sudo mkdir $INSTALLDIR/shell
echo Created Quickshell directory: $INSTALLDIR/shell

sudo mv ./../Quickshell/ $INSTALLDIR/shell
echo Moved Quickshell files to directory: $INSTALLDIR/shell

sudo mkdir /opt/merrydsktop/app
echo Created Management directory: /opt/merrydsktop/app

sudo mv ./../Management/ $INSTALLDIR/app
echo Moved Management files to directory: $INSTALLDIR/app

sudo chown -R $CURRENTUSER:$CURRENTUSER $INSTALLDIR
echo Granted $CURRENTUSER permissions to MerryDesktop files!

ln -s $INSTALLDIR/hypr ~/.config
echo Connected MerryDesktop Hyprland config!

ln -s $INSTALLDIR/shell ~/.config/quickshell
echo Connected MerryDesktop Quickshell config!

