obj-m := main2af.o
main2af-y := main2_lens.o common/ak7371af/AK7371AF.o common/ak7374af/AK7374AF.o common/aw8601csraf/AW8601CSRAF.o common/bu64748af/bu64748af.o common/bu64748af/bu64748_function.o common/dw9718taf/DW9718TAF.o common/gt9772af/GT9772AF.o common/lc898212xdaf_f/LC898212XDAF_F.o common/lc898212xdaf_f/LC89821x_STMV.o common/lc898217afa/LC898217AFA.o common/lc898217afb/LC898217AFB.o common/lc898217afc/LC898217AFC.o common/lc898217af/LC898217AF.o
include $(B05)/common.mk
ccflags-y += $(DEFS) $(INCS) $(WARN)
ccflags-y += -I$(src) -I$(src)/inc -I$(src)/common/lc898212xdaf_f/inc
