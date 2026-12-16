################################################################################
#
# mailbox-driver
#
################################################################################
# SITE is the repo root (not driver/mailbox) so the Kbuild include of ../../common works
# inside Buildroot's copy of the sources.
MAILBOX_DRIVER_VERSION = 1.0
MAILBOX_DRIVER_SITE = $(BR2_EXTERNAL_JC_ARTY_PATH)/..
MAILBOX_DRIVER_SITE_METHOD = local
MAILBOX_DRIVER_LICENSE = GPL-2.0
MAILBOX_DRIVER_MODULE_SUBDIRS = driver/mailbox

# %TODO(P4d): read the Buildroot manual's "Infrastructure for packages building kernel
# modules" section and explain in your SDD what these two lines do and why the order matters.
$(eval $(kernel-module))
$(eval $(generic-package))
