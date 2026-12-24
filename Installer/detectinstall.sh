# This script is known to work on Arch Linux!
# (yes StarShaper uses arch btw she abanddoned Windows long time ago <3)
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


# if [[sed -n 's/^ID="\?\([^"]*\)"\?$/\1/p' /etc/os-release ]] = "arch"

if [[ ! -r /etc/os-release ]]; then
    echo "Cannot read /etc/os-release" >&2
    exit 1
fi
source /etc/os-release
ids=" ${ID:-} ${ID_LIKE:-} "
case "$ids" in
    *" debian "*|*" ubuntu "*)
        family=debian
        ;;
    *" rhel "*|*" fedora "*|*" centos "*)
        family=rhel
        ;;
    *" arch "*)
        family=archbtw
        ;;
    *" suse "*|*" opensuse "*)
        family=suse
        ;;
    *)
        family=unknown
        ;;
esac

if [[family == debian ]]; then
    bash ./debian.sh
elif [[family == archbtw]]; then
    bash ./archbtw.sh
elif [[family == suse]]; then
    bash ./suse.sh
elif [[family == rhel]]; then
    bash ./rhel.sh
elif [[family == unknown]]; then
    echo Distro not detected. Please use install.sh instead of this script.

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
