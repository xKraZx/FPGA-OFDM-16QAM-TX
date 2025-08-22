# Copyright (C) 2025  AGH University of Science and Technology
# MTM UEC2
# Author: Piotr Kaczmarczyk
#
# Description:
# Additional tcl commands for a simulation with xsim

set duration $::env(DURATION)
# Specify waves to be saved during the simulation
log_wave *      # top module signals only
# log_wave -r * # all the design signals

# Run the simulation untill $finish
run $duration

# Show waveforms
add_wave /      # top module signals only
# add_wave -r / # all the design signals
