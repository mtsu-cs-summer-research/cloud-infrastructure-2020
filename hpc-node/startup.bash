#!/bin/bash

# Configure timezone
# ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# Regenerate SSH host key
/bin/rm -v /etc/ssh/ssh_host_*
# echo "#!/bin/sh\nexit 0" > /usr/sbin/policy-rc.d
dpkg-reconfigure -f noninteractive openssh-server
chmod 600 /etc/ssh/*_key

if [ -f /etc/sssd/sssd.conf.tmp ]; then
  echo "Configuring /etc/sssd/sssd.conf"
  cat /etc/sssd/sssd.conf.tmp > /etc/sssd/sssd.conf
  chmod 600 /etc/sssd/sssd.conf
  chown root:root /etc/sssd/sssd.conf
fi

if [ -f /etc/krb5.conf.tmp ]; then
  echo "Configuring /etc/krb5.conf"
  cat /etc/krb5.conf.tmp > /etc/krb5.conf
  chmod 644 /etc/krb5.conf
  chown root:root /etc/krb5.conf
fi

if [ -f /etc/munge/munge.key.tmp ]; then
  echo "Configuring node for mpi cluster: `hostname`"
  cat /etc/munge/munge.key.tmp > /etc/munge/munge.key
  chmod 600 /etc/munge/munge.key
  chown munge:munge /etc/munge/munge.key

  systemctl enable munge

  if [[ `hostname` =~ ^node-[0-9]+$ ]]; then
    echo "Node type: compute"
    systemctl disable slurmctld
    systemctl enable slurmd
  else
    echo "Node type: login"
    systemctl enable slurmctld
    systemctl disable slurmd
  fi
fi

# Just wait
exec /sbin/init

