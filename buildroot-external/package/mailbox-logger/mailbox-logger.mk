################################################################################
#
# mailbox-logger
#
################################################################################
MAILBOX_LOGGER_VERSION = 1.0
MAILBOX_LOGGER_SITE = $(BR2_EXTERNAL_JC_ARTY_PATH)/..
MAILBOX_LOGGER_SITE_METHOD = local
MAILBOX_LOGGER_LICENSE = MIT

define MAILBOX_LOGGER_BUILD_CMDS
	$(TARGET_MAKE_ENV) $(MAKE) $(TARGET_CONFIGURE_OPTS) -C $(@D)/userspace/mailbox-logger
endef

define MAILBOX_LOGGER_INSTALL_TARGET_CMDS
	# %TODO(P5b): install the binary into the target filesystem. Either call the
	#   Makefile's install rule with DESTDIR=$(TARGET_DIR), or use
	#   $(INSTALL) -D -m 0755 <built binary> $(TARGET_DIR)/usr/bin/mailbox-logger
endef

$(eval $(generic-package))
