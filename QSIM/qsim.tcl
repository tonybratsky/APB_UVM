# add source tcl file:
#	QuestaSim> source F:/APB_UVM/QSIM/qsim.tcl  # source <dir>/<project_name>/qsim/qsim.tcl
#
# run complile command (aliase)
#	QuestaSim> c_all

#Start sim in Windows 
# cd F:\APB_UVM\QSIM
# & "C:\questasim64_2021.1\win64\vsim.exe" -c -do "source qsim.tcl"
#
#run tcl comands
#
#
#

set prjPath   "F:/APB_UVM"
set uvmPath   "${prjPath}/UVM"
set dutPath   "${prjPath}/DUT"

set testPath  "${uvmPath}/test"

set VLOG_INC " +incdir+${uvmPath}"
set VLOG_CMD "vlog -O0 -incr -mfcu -sv"
set VSIM_CMD "vsim -voptargs=+acc"

#  Clear Transcript and Console
alias clear {
	.main clear
}

# Compile DUT
alias c_dut {
    puts "\n--------------- Compile DUT"

    set v_inc ${VLOG_INC}
    append v_inc " +incdir+${dutPath}"

    set v_cmd ${VLOG_CMD}
    append v_cmd ${v_inc}

    eval "${v_cmd} ${dutPath}/apb_pkg.sv"
    eval "${v_cmd} ${dutPath}/apb_csr.sv"

    puts "--------------- Compile DUT - END\n"
}

# Compile TOP
alias c_top {
	puts "--------------- Compile TOP"

	set v_inc ${VLOG_INC}
	append v_inc " +incdir+${testPath}"
  
	set v_cmd ${VLOG_CMD}
	append v_cmd ${v_inc}

    eval "${v_cmd} ${testPath}/mk_pkg.sv"
	eval "${v_cmd} ${testPath}/sync.sv"
	eval "${v_cmd} ${testPath}/APB_protocol_checker.sv"
	eval "${v_cmd} ${testPath}/APB_IF.sv"
	eval "${v_cmd} ${testPath}/APB_TOP.sv"

	puts "--------------- Compile TOP - END\n"
}

# Compile
alias c_all {
    set start_compile [clock seconds]
	puts "--------------- Start compile at: [clock format $start_compile -format {%d.%m.%Y %H:%M:%S}]\n"

    c_dut
	c_top

	set end_compile [clock seconds]
	puts "--------------- End compile at: [clock format $end_compile -format {%d.%m.%Y %H:%M:%S}]"
}

alias ld {
    eval "vsim -voptargs=+acc top +UVM_TESTNAME=apb_tst"
}

alias rl {
    restart -force
}

alias rn {
    log -r /*
    run -all
}

alias rr {
    rl
    rn
}

alias rt {
    c_tst
    rr
}

alias ry {
    c_xml
    rr
}

alias rx {
    c_all
    rr
}

alias aw {
    if [ file exist work wave.do ] {
        do wave.do
    }
}

alias dq {
    do qsim.tcl
}
