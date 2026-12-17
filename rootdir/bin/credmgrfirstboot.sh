#!/vendor/bin/sh
CREDFOLDER=/data/credmgr
LOG=$CREDFOLDER/credmgr.log

# start new log file
echo -e "\n*********************************\n$(date) - $0 started" > $LOG

# simple error function writing to kernel buffer and logfile
F_ERR(){
    ERR="$1"
    MSG="$2"
    if [ $ERR -ne 0 ];then
        echo "CREDINIT: $MSG failed!" >> $LOG
        exit $ERR
    else
	echo "CREDINIT: $MSG finished successfully" >> $LOG
    fi
}

# If credmgrd data doesn't match our
CREDMGRCNT=$(find $CREDFOLDER -group system -type f -name "credmgr.db" | wc -l )

echo -e "credmgr folder:\n$(ls -la $CREDFOLDER)\ncredmgr match (if any):" >> $LOG
find $CREDFOLDER -group system -type f -name "credmgr.db" >> $LOG


if [ "x$CREDMGRCNT" == "x0" ]; then
	# init created and labelled the folder. Never rename a directory under /data here.
	echo "CREDINIT: cp initial file" >> $LOG 2>&1
	cp -v /vendor/CredentialManagerData /cache/CredentialManagerData >> $LOG 2>&1
	F_ERR $? "copy CredentialManagerData"
	chown system:system /cache/CredentialManagerData >> $LOG 2>&1
	F_ERR $? "chown CredentialManagerData"
else
	F_ERR 0 "credmgr found already. no preparation required."
fi

# Tell init we are ready
setprop sys.credmgrdready true
F_ERR $? "setting property"
