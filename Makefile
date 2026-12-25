.PHONY: rtl rtl-selfcheck rtl-exhaustive model synth pnr sta gls audit

rtl:
	bash scripts/run_rtl.sh original

rtl-selfcheck:
	bash scripts/run_rtl.sh selfcheck

rtl-exhaustive:
	bash scripts/run_rtl.sh exhaustive

model:
	python3 tools/check_booth_model.py

synth:
	cd synthesis && genus -files genus_synth.tcl

pnr:
	cd physical_design && innovus -stylus -files innovus_implement.tcl

sta:
	cd physical_design && tempus -stylus -files ../sta/tempus_run.tcl

gls:
	bash scripts/run_gls.sh

audit:
	python3 tools/audit_public.py
