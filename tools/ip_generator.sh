
git clean -fXd fpga

cd fpga
vivado -mode tcl -source scripts/ip_generator.tcl
cd ${ROOT_DIR}