CURRENTUSER=$(whoami)
INSTALLDIR="/opt/merrydesktop"

cd ..
echo Moved to root of cloned folder..
mv ./Management $INSTALLDIR/app 
echo Updated Management from cloned repository.
echo Finished.