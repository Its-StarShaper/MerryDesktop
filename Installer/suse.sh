echo Refreshing Zypper..
sudo zypper refresh
echo Adding AvengeMedia Zypper repo containing Quickshell..
sudo zypper addrepo https://download.opensuse.org/repositories/home:/AvengeMedia:/danklinux/openSUSE_Tumbleweed/home:AvengeMedia:danklinux.repo
echo Refreshing Zypper AGAIN..
sudo zypper refresh
echo Installing dependencies..
sudo zypper install --no-recommends hyprland quickshell yazi fastfetch kitty
echo Finished.