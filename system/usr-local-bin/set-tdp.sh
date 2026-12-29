#!/bin/bash
# Использование: set-tdp.sh <PL1_Вт> <PL2_Вт> <acpi_platform_profile>

PL1=$(( $1 * 1000000 ))
PL2=$(( $2 * 1000000 ))
PROFILE=$3

# 1. Профиль вентиляторов и EC Asus (low-power / balanced / performance)
if [ -f /sys/firmware/acpi/platform_profile ]; then
    echo "$PROFILE" > /sys/firmware/acpi/platform_profile 2>/dev/null
fi

# 2. Лимиты MSR (intel-rapl)
echo "$PL1" > /sys/class/powercap/intel-rapl/intel-rapl:0/constraint_0_power_limit_uw 2>/dev/null
echo "$PL2" > /sys/class/powercap/intel-rapl/intel-rapl:0/constraint_1_power_limit_uw 2>/dev/null

# 3. Лимиты MMIO (intel-rapl-mmio)
echo "$PL1" > /sys/devices/virtual/powercap/intel-rapl-mmio/intel-rapl-mmio:0/constraint_0_power_limit_uw 2>/dev/null
echo "$PL2" > /sys/devices/virtual/powercap/intel-rapl-mmio/intel-rapl-mmio:0/constraint_1_power_limit_uw 2>/dev/null
