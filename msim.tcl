set work_dir "F:/APB_UVM"
#set top_file "${work_dir}/top.sv"

#source F:/APB_UVM/UVM/test/msim.tcl 

alias add_files {
		if [ file exist rtl ] {} else { vlib rtl } 
		
			eval vlog -O0 -sv -work rtl ${work_dir}/UVM/test/sync.sv 		   -L rtl
			eval vlog -O0 -sv -work rtl ${work_dir}/UVM/test/mk_pkg.sv 		   -L rtl
			eval vlog -O0 -sv -work rtl ${work_dir}/UVM/test/APB_IF.sv 		   -L rtl
			eval vlog -O0 -sv -work rtl ${work_dir}/DUT/apb_pkg.sv 		       -L rtl
			eval vlog -O0 -sv -work rtl ${work_dir}/DUT/apb_csr.sv 		       -L rtl
			eval vlog -O0 -sv -work rtl ${work_dir}/UVM/test/APB_top.sv  	   -L rtl
	
}

alias ld {
	vsim -voptargs=+acc rtl.apb_top
}

alias rn {
	log -r /*
	run -all
}

alias rl {
	restart -force
}

alias rr {   
	rl
	rn	
}

alias rx {
	c_all
	rr	
}

alias aw {
	add wave -position insertpoint sim:/uvm_root/uvm_test_top/*
	
}
alias c_all {
	add_files
	ld
	rn
	#aw
}
