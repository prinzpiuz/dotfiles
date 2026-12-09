# Laptop power and thermal management, plus system info. tlp is configured by
# the tlp-setup target in makefile; thermald (Intel thermal daemon) starts
# from its packaged systemd unit.
APT += tlp thermald fastfetch
