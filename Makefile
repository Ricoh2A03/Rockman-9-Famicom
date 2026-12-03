# A Makefile that compiles all .c and .s files in "src" and "res" 
# subdirectories and places the output in a "obj" subdirectory

# If you move this project you can change the directory 
# to match your cc65 root directory (ex: CC65_HOME = "C:/cc65/"
ifndef CC65_HOME
	CC65_HOME = C:/cc65/
endif

CL65 = $(CC65_HOME)bin/cl65 # compile and link utility

CA65 = $(CC65_HOME)bin/ca65 # compiler
LD65 = $(CC65_HOME)bin/ld65 # linker

# You can set the name of the compiled file here
PROJECTNAME = main

# Target platform
TARGET		= nes

# Subdirectories
SRCDIR      = src
OBJDIR      = obj
RESDIR      = res
LIBDIR		= lib

# CHANGE OUTPUT FILE EXTENSION HERE !!!
BINS	    = $(OBJDIR)/$(PROJECTNAME).nes
CSOURCES    = $(foreach dir,$(SRCDIR),$(notdir $(wildcard $(dir)/*.c))) $(foreach dir,$(RESDIR),$(notdir $(wildcard $(dir)/*.c)))
ASMSOURCES  = $(foreach dir,$(SRCDIR),$(notdir $(wildcard $(dir)/*.s))) \
			  $(foreach dir,$(LIBDIR),$(notdir $(wildcard $(dir)/*.s)))

OBJS        = $(CSOURCES:%.c=$(OBJDIR)/%.o) $(ASMSOURCES:%.s=$(OBJDIR)/%.o)

all:	prepare $(BINS)

# Compile .c files in "src/" to .o object files
$(OBJDIR)/%.o:	$(SRCDIR)/%.c
	$(CL65) -c -o $@ $<

# Compile .s assembly files in "lib/" to .o object files
$(OBJDIR)/%.o:	$(LIBDIR)/%.s
	$(CL65) -c -o $@ $<

# Compile .c files in "res/" to .o object files
$(OBJDIR)/%.o:	$(RESDIR)/%.c
	$(CL65) -c -o $@ $<

# Compile .s assembly files in "src/" to .o object files
$(OBJDIR)/%.o:	$(SRCDIR)/%.s
	$(CL65) -c -o $@ $<

# If needed, compile .c files in "src/" to .s assembly files
# (not required if .c is compiled directly to .o)
#$(OBJDIR)/%.s:	$(SRCDIR)/%.c
#	$(LCC) $(LCCFLAGS) -S -o $@ $<

# Link the compiled object files into a target platform file
$(BINS):	$(OBJS)
	$(CL65) -t $(TARGET) -C nes_mmc3_chr_rom.cfg -o $(BINS) $(OBJS)
#	$(LD65) -C nes_mmc3_chr_rom.cfg -o $(BINS) $(OBJS) --dbgfile $(PROJECTNAME).mlb -Ln $(TARGET).labels.txt
#	$(CL65) -t $(TARGET) -C nes_mmc3_chr_rom.cfg -o $(BINS) $(OBJS)
#	python fceux_symbols.py $(PROJECTNAME)

prepare:
	mkdir -p $(OBJDIR)

clean:
#	rm -f  *.gb *.ihx *.cdb *.adb *.noi *.map
	rm -f  $(OBJDIR)/*.o*

##-m map_test
