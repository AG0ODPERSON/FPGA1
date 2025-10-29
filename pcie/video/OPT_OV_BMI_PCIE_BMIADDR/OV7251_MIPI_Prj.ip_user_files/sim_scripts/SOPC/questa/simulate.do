onbreak {quit -f}
onerror {quit -f}

vsim -t 1ps -lib xil_defaultlib SOPC_opt

do {wave.do}

view wave
view structure
view signals

do {SOPC.udo}

run -all

quit -force
