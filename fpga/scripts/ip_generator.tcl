
source scripts/project_details.tcl

proc setup_all_ips {} {
    foreach ip_def $::ip_list {
        set ip $ip_def

        set module_name [dict get $ip module_name]
        set ip_dir "../ip"
        set ip_xci "${ip_dir}/${module_name}/${module_name}.xci"

        if { [file exists $ip_xci] } {
            puts "Existing IP: $ip_xci"
        } else {
            puts "Creating IP: $module_name"
            file mkdir $ip_dir

            create_project -in_memory -part xc7a35tcpg236-1

            create_ip \
                -name        [dict get $ip name] \
                -vendor      [dict get $ip vendor] \
                -library     [dict get $ip library] \
                -version     [dict get $ip version] \
                -module_name $module_name \
                -dir         $ip_dir

            set ip_obj [get_ips $module_name]
            set params [dict get $ip params]
            puts $params
            set_property -dict $params $ip_obj

            generate_target all [get_ips]
            synth_ip [get_ips]
            close_project
        }
    }
}

setup_all_ips
exit