#!/bin/bash
# strip-local is a git clean filter. It removes the lines that installers
# append to tracked dotfiles, so that machine specific changes never reach
# the index. It reads the file on stdin and writes the cleaned file on stdout.
#  - Drops the "added by Docker Desktop" block and the blank line after it.
#  - Drops everything after the vim modeline ("# vim:" or "; vim:").
awk '
	skip_blank && /^$/ { skip_blank = 0; next }
	/^# The following lines were added by Docker Desktop/ { in_docker = 1 }
	in_docker {
		if (/^# End of Docker Desktop section/) { in_docker = 0; skip_blank = 1 }
		next
	}
	{ skip_blank = 0; print }
	/^[#;] vim:/ { exit }
'

# vim: noet
