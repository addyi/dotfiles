# ------------------------------------------------------------------------------
# LARDIS Oh-My-Zsh Plugin
# Custom aliases for Gradle commands optimized for LARDIS development workflows
# ------------------------------------------------------------------------------

# All apps
alias baa!='gradle assemble'
alias baad!='gradle assembleDebug'
alias baar!='gradle assembleRelease'
alias bab!='gradle build'
alias bac!='gradle check'

# Mobile
alias bma='gradle :Mobile:assemble'
alias bmad='gradle :Mobile:assembleDebug'
alias bmar='gradle :Mobile:assembleRelease'
alias bmb='gradle :Mobile:build'

# OTA service
alias boa='gradle :app:assemble'
alias boad='gradle :app:assembleDebug'
alias boar='gradle :app:assembleRelease'
alias bob='gradle :app:build'

# Launcher
alias bla='gradle :Launcher:assemble'
alias blad='gradle :Launcher:assembleDebug'
alias blar='gradle :Launcher:assembleRelease'
alias blb='gradle :Launcher:build'

# Copy apk tasks
alias bcm='gradle buildOneApps'
alias bco='gradle buildOtaApks'
alias bcp='gradle buildPersoApks'

# Clean
alias bxx='gradle clean'

# Code Quality, Formatting & Linting
alias bdb='gradle detektBaseline'
alias bdc='gradle detekt'
alias bdgc='gradle detektGenerateConfig'
alias bdm='gradle detektMain'
alias bkc='gradle ktlintCheck'
alias bkf='gradle ktlintFormat'
alias bkfd='gradle ktlintFormat detekt'

# Daemon, Environment & Utility Tasks
alias buds!='gradle --stop'
alias budst='gradle --status'
alias bujt='gradle -q javaToolchains'
alias buudj='gradle updateDaemonJvm --jvm-version=21 --jvm-vendor=jbr'

alias ldir="cd ~/dev/lardis"
alias lmob="cd ~/dev/lardis/mobile"
