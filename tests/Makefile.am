# This file is part of flex.

# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions
# are met:

# 1. Redistributions of source code must retain the above copyright
#    notice, this list of conditions and the following disclaimer.
# 2. Redistributions in binary form must reproduce the above copyright
#    notice, this list of conditions and the following disclaimer in the
#    documentation and/or other materials provided with the distribution.

# Neither the name of the University nor the names of its contributors
# may be used to endorse or promote products derived from this software
# without specific prior written permission.

# THIS SOFTWARE IS PROVIDED ``AS IS'' AND WITHOUT ANY EXPRESS OR
# IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED
# WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
# PURPOSE.

AM_CFLAGS = $(WARNINGFLAGS)

TESTS = $(check_PROGRAMS) options.cn skel_option.skel m4_injection.inj header_file_error.hfe fallthrough.ft bufsiz.bs flexlexer_header.hdr prefix_odr.odr names_compat.nc quoted_nul.nul line_placement.lp line_filename.lf define_option.def call_arguments.ca option_value.ov yywrap_declaration.ywd outfile_delete.od recursive_definition.rd repeat_count_overflow.rco many_definitions.mdf escape_sequence.esc main_option.mo every_option.eo examples.ex

# The script testwrapper.sh will run most tests as is. A couple tests
# in the suite end in .direct, .cn. and the like so that we can pass
# different arguments to the test runner. We list those extensions so
# automake knows how to distinguish between the various kinds of tests
# we have.

TEST_EXTENSIONS = .direct .cn .skel .inj .hfe .ft .bs .hdr .odr .nc .nul .lp .lf .def .ca .ov .ywd .od .rd .rco .mdf .esc .mo .eo .ex .i3 .pthread .opt .ser .ver

LOG_COMPILER = $(SHELL) $(srcdir)/testwrapper.sh
AM_LOG_FLAGS = -d $(srcdir) -r

DIRECT_LOG_COMPILER = $(SHELL) $(srcdir)/testwrapper-direct.sh
AM_DIRECT_LOG_FLAGS = -b $(abs_builddir) -s $(srcdir)

CN_LOG_COMPILER = $(SHELL) $(srcdir)/options.cn
AM_CN_LOG_FLAGS = $(FLEX)

SKEL_LOG_COMPILER = $(SHELL) $(srcdir)/skel_option.skel
AM_SKEL_LOG_FLAGS = $(FLEX)
INJ_LOG_COMPILER = $(SHELL) $(srcdir)/m4_injection.inj
AM_INJ_LOG_FLAGS = $(FLEX)
HFE_LOG_COMPILER = $(SHELL) $(srcdir)/header_file_error.hfe
AM_HFE_LOG_FLAGS = $(FLEX)
RCO_LOG_COMPILER = $(SHELL) $(srcdir)/repeat_count_overflow.rco
AM_RCO_LOG_FLAGS = $(FLEX)
FT_LOG_COMPILER = $(SHELL) $(srcdir)/fallthrough.ft
AM_FT_LOG_FLAGS = $(FLEX) "$(CC)" "$(CXX)" $(top_srcdir)/src
BS_LOG_COMPILER = $(SHELL) $(srcdir)/bufsiz.bs
AM_BS_LOG_FLAGS = $(FLEX) "$(CC)" "$(CXX)" $(top_srcdir)/src
HDR_LOG_COMPILER = $(SHELL) $(srcdir)/flexlexer_header.hdr
AM_HDR_LOG_FLAGS = $(FLEX) "$(CXX)" $(top_builddir)/src
ODR_LOG_COMPILER = $(SHELL) $(srcdir)/prefix_odr.odr
AM_ODR_LOG_FLAGS = $(FLEX) "$(CXX)"
NC_LOG_COMPILER = $(SHELL) $(srcdir)/names_compat.nc
AM_NC_LOG_FLAGS = $(FLEX) "$(CC)" "$(CXX)"
NUL_LOG_COMPILER = $(SHELL) $(srcdir)/quoted_nul.nul
AM_NUL_LOG_FLAGS = $(FLEX)
LP_LOG_COMPILER = $(SHELL) $(srcdir)/line_placement.lp
AM_LP_LOG_FLAGS = $(FLEX)
LF_LOG_COMPILER = $(SHELL) $(srcdir)/line_filename.lf
AM_LF_LOG_FLAGS = $(FLEX) "$(CC)"
DEF_LOG_COMPILER = $(SHELL) $(srcdir)/define_option.def
AM_DEF_LOG_FLAGS = $(FLEX)
CA_LOG_COMPILER = $(SHELL) $(srcdir)/call_arguments.ca
AM_CA_LOG_FLAGS = $(FLEX)
OV_LOG_COMPILER = $(SHELL) $(srcdir)/option_value.ov
AM_OV_LOG_FLAGS = $(FLEX)
YWD_LOG_COMPILER = $(SHELL) $(srcdir)/yywrap_declaration.ywd
AM_YWD_LOG_FLAGS = $(FLEX) "$(CC)"
OD_LOG_COMPILER = $(SHELL) $(srcdir)/outfile_delete.od
AM_OD_LOG_FLAGS = $(FLEX)
RD_LOG_COMPILER = $(SHELL) $(srcdir)/recursive_definition.rd
AM_RD_LOG_FLAGS = $(FLEX)
MDF_LOG_COMPILER = $(SHELL) $(srcdir)/many_definitions.mdf
AM_MDF_LOG_FLAGS = $(FLEX)
ESC_LOG_COMPILER = $(SHELL) $(srcdir)/escape_sequence.esc
AM_ESC_LOG_FLAGS = $(FLEX)
MO_LOG_COMPILER = $(SHELL) $(srcdir)/main_option.mo
AM_MO_LOG_FLAGS = $(FLEX) "$(CC)" "$(CXX)" $(top_srcdir)/src
EO_LOG_COMPILER = $(SHELL) $(srcdir)/every_option.eo
AM_EO_LOG_FLAGS = $(FLEX) "$(CC)" "$(CXX)" $(top_srcdir)/src
EX_LOG_COMPILER = $(SHELL) $(srcdir)/examples.ex
AM_EX_LOG_FLAGS = $(FLEX) "$(CC)" "$(CXX)" "$(MAKE)" $(top_srcdir)

I3_LOG_COMPILER = $(SHELL) $(srcdir)/testwrapper.sh
AM_I3_LOG_FLAGS = -i $(srcdir)/cxx_yywrap.txt -i $(srcdir)/cxx_yywrap.txt -i $(srcdir)/cxx_yywrap.txt

PTHREAD_LOG_COMPILER = $(SHELL) $(srcdir)/testwrapper.sh
AM_PTHREAD_LOG_FLAGS = -i $(srcdir)/pthread_1.txt -i $(srcdir)/pthread_2.txt -i $(srcdir)/pthread_3.txt -i $(srcdir)/pthread_4.txt -i $(srcdir)/pthread_5.txt

OPT_LOG_COMPILER = $(SHELL) $(srcdir)/testwrapper.sh
AM_OPT_LOG_FLAGS = -d $(srcdir) -i $(srcdir)/tableopts.txt -r

SER_LOG_COMPILER = $(SHELL) $(srcdir)/testwrapper.sh
AM_SER_LOG_FLAGS = -d $(builddir) -i $(srcdir)/tableopts.txt -r

VER_LOG_COMPILER = $(SHELL) $(srcdir)/testwrapper.sh
AM_VER_LOG_FLAGS = -d $(builddir) -i $(srcdir)/tableopts.txt -r

AM_YFLAGS = -d -p test
AM_CPPFLAGS = -I$(top_builddir)/src -I$(top_srcdir)/src -I$(srcdir)

check_PROGRAMS = $(RULESET_TESTS) $(SPORADIC_TESTS) $(DIRECT_TESTS) $(I3_TESTS) $(PTHREAD_TESTS)

SPORADIC_TESTS = \
	alloc_extra_r \
	alloc_extra_c99 \
	bison_nr \
	bison_yylloc \
	bison_yylval \
	at_bol_member \
	at_bol_fast \
	declared_yyinput \
	declared_yyinput_r \
	declared_yyunput \
	cxx_yyunput_member \
	cxx_yydecl_yyclass \
	cxx_nodefault \
	cxx_yy_input \
	noyyread \
	noyyread_r \
	noyyread_cxx \
	yyterminate \
	yyterminate_cxx \
	yyterminate_c99 \
	noyypanic \
	noyypanic_cxx \
	noyypanic_reentrant \
	buf_size_section1 \
	fatal_error_name \
	user_yy_functions \
	no_backing_up \
	yy_break \
	full_8bit \
	eof_continued \
	fast_nul \
	fast_nul_tables \
	bar_eol \
	batch_nul \
	batch_nul_c99 \
	nul_ec_c99 \
	nul_ec_compressed_c99 \
	nul_ec_go \
	nul_meta_ecs \
	yyinput_buffer \
	yyinput_buffer_c99 \
	restart_null \
	restart_null_r \
	restart_null_c99 \
	restart_empty_string \
	restart_empty_string_c99 \
	restart_string_reject \
	restart_string_reject_c99 \
	realloc_failure \
	realloc_failure_c99 \
	input_failure \
	input_failure_c99 \
	input_failure_go \
	input_failure_cxx \
	buffer_size \
	buffer_size_r \
	buffer_size_c99 \
	buffer_size_cxx \
	yyinput_eof \
	yyinput_eof_r \
	yyinput_eof_c99 \
	yytext_input \
	yytext_input_c99 \
	unput_input \
	input_yyless \
	input_yyless_c99 \
	large_tables \
	legacy_hooks \
	buffer_typedef_legacy \
	c_cxx_buffer_typedef_legacy \
	c_cxx_nr \
	c_cxx_r \
	cxx_c_buffer_state \
	cxx_basic \
	cxx_buffer_stack \
	cxx_buffer_typedef_legacy \
	cxx_legacy_members \
	cxx_multiple_scanners \
	cxx_reject \
	cxx_restart \
	cxx_yyinput_eof \
	echo_override_r \
	flex_debug_nr \
	flex_debug_prefix_nr \
	header_nr \
	header_r \
	legacy_defines_nr \
	line_directives \
	lineno_generated \
	long_call_c99 \
	mem_nr \
	mem_r \
	mem_c99 \
	multiple_scanners_nr \
	multiple_scanners_r \
	no_input_unput_r \
	prefix_nr \
	prefix_r \
	prefix_c99 \
	bufsize_const_c99 \
	quotes \
	scan_length_c99 \
	start_stack_top \
	start_stack_top_c99 \
	start_stack_top_cxx \
	start_stack_top_reentrant \
	start_stack_underflow \
	start_stack_underflow_c99 \
	string_nr \
	string_r \
	string_c99 \
	string_lineno_r \
	string_lineno_c99 \
	tables_fload_bad \
	tables_verify_bad \
	top \
	user_input_r \
	yyextra_nr \
	yyextra_c99 \
	yyextra_value_r \
	yyextra_value_c99 \
	yyreject_implicit_nr \
	yyreject_implicit_r \
	yyreject_implicit_c99


DIRECT_TESTS = \
	include_by_buffer.direct \
	include_by_push.direct \
	include_by_reentrant.direct \
	rescan_nr.direct \
	rescan_r.direct \
	scan_length.direct \
	state_buf.direct \
	state_buf_multiple.direct \
	state_buf_push.direct

I3_TESTS = \
	cxx_yywrap.i3 \
	yywrap_r.i3

PTHREAD_TESTS = \
	pthread.pthread

alloc_extra_r_SOURCES = alloc_extra_r.l
alloc_extra_c99_SOURCES = alloc_extra_c99.l
if HAVE_BISON
bison_nr_SOURCES = bison_nr_scanner.l bison_nr_parser.y bison_nr_main.c
nodist_bison_nr_SOURCES = bison_nr_parser.h bison_nr_scanner.h
bison_yylloc_SOURCES = bison_yylloc_scanner.l bison_yylloc_parser.y bison_yylloc_main.c
nodist_bison_yylloc_SOURCES = bison_yylloc_parser.h bison_yylloc_scanner.h
bison_yylval_SOURCES = bison_yylval_scanner.l bison_yylval_parser.y bison_yylval_main.c
nodist_bison_yylval_SOURCES = bison_yylval_parser.h bison_yylval_scanner.h
else
bison_nr_SOURCES = no_bison_stub.c
bison_yylloc_SOURCES = no_bison_stub.c
bison_yylval_SOURCES = no_bison_stub.c
endif
at_bol_member_SOURCES = at_bol_member.l
at_bol_fast_SOURCES = at_bol_fast.l
declared_yyinput_SOURCES = declared_yyinput.l
declared_yyinput_r_SOURCES = declared_yyinput_r.l
declared_yyunput_SOURCES = declared_yyunput.l
# The C++ tests need a C++ compiler. Without one, each is built from a
# stub that exits with the status of a skipped test, so the test run says
# which ones were left out, as it does for the tests that need bison.
# Automake would link the stubs with the C++ linker, so say otherwise.
if HAVE_CXX
cxx_yyunput_member_LINK = $(CXXLINK)
buffer_size_cxx_LINK = $(CXXLINK)
input_failure_cxx_LINK = $(CXXLINK)
cxx_yydecl_yyclass_LINK = $(CXXLINK)
cxx_nodefault_LINK = $(CXXLINK)
cxx_yy_input_LINK = $(CXXLINK)
noyyread_cxx_LINK = $(CXXLINK)
yyterminate_cxx_LINK = $(CXXLINK)
noyypanic_cxx_LINK = $(CXXLINK)
c_cxx_buffer_typedef_legacy_LINK = $(CXXLINK)
c_cxx_nr_LINK = $(CXXLINK)
c_cxx_r_LINK = $(CXXLINK)
cxx_c_buffer_state_LINK = $(CXXLINK)
cxx_basic_LINK = $(CXXLINK)
cxx_buffer_stack_LINK = $(CXXLINK)
cxx_buffer_typedef_legacy_LINK = $(CXXLINK)
cxx_legacy_members_LINK = $(CXXLINK)
cxx_multiple_scanners_LINK = $(CXXLINK)
cxx_reject_LINK = $(CXXLINK)
cxx_restart_LINK = $(CXXLINK)
cxx_yyinput_eof_LINK = $(CXXLINK)
cxx_yywrap_i3_LINK = $(CXXLINK)
start_stack_top_cxx_LINK = $(CXXLINK)
state_buf_direct_LINK = $(CXXLINK)
state_buf_multiple_direct_LINK = $(CXXLINK)
cxx_yyunput_member_SOURCES = cxx_yyunput_member.ll
buffer_size_cxx_SOURCES = buffer_size_cxx.ll
input_failure_cxx_SOURCES = input_failure_cxx.ll
cxx_yydecl_yyclass_SOURCES = cxx_yydecl_yyclass.ll
cxx_nodefault_SOURCES = cxx_nodefault.ll
cxx_yy_input_SOURCES = cxx_yy_input.ll
noyyread_cxx_SOURCES = noyyread_cxx.ll
yyterminate_cxx_SOURCES = yyterminate_cxx.ll
noyypanic_cxx_SOURCES = noyypanic_cxx.ll
c_cxx_buffer_typedef_legacy_SOURCES = c_cxx_buffer_typedef_legacy.lll
c_cxx_nr_SOURCES = c_cxx_nr.lll
c_cxx_r_SOURCES = c_cxx_r.lll
cxx_c_buffer_state_SOURCES = \
	cxx_c_buffer_state_main.cc \
	cxx_c_buffer_state_flex_first.cc \
	cxx_c_buffer_state_c.lll \
	cxx_c_buffer_state_cpp.ll
nodist_cxx_c_buffer_state_SOURCES = cxx_c_buffer_state_c.h
cxx_basic_SOURCES = cxx_basic.ll
cxx_buffer_stack_SOURCES = cxx_buffer_stack.ll
cxx_buffer_typedef_legacy_SOURCES = cxx_buffer_typedef_legacy.ll
cxx_legacy_members_SOURCES = cxx_legacy_members.ll
cxx_reject_SOURCES = cxx_reject.ll
cxx_restart_SOURCES = cxx_restart.ll
cxx_yyinput_eof_SOURCES = cxx_yyinput_eof.ll
cxx_multiple_scanners_SOURCES = cxx_multiple_scanners_main.cc cxx_multiple_scanners_1.ll cxx_multiple_scanners_2.ll
cxx_yywrap_i3_SOURCES = cxx_yywrap.ll
start_stack_top_cxx_SOURCES = start_stack_top_cxx.ll
state_buf_direct_SOURCES = state_buf.direct.lll
state_buf_multiple_direct_SOURCES = state_buf_multiple.direct.lll
else
cxx_yyunput_member_LINK = $(LINK)
buffer_size_cxx_LINK = $(LINK)
input_failure_cxx_LINK = $(LINK)
cxx_yydecl_yyclass_LINK = $(LINK)
cxx_nodefault_LINK = $(LINK)
cxx_yy_input_LINK = $(LINK)
noyyread_cxx_LINK = $(LINK)
yyterminate_cxx_LINK = $(LINK)
noyypanic_cxx_LINK = $(LINK)
c_cxx_buffer_typedef_legacy_LINK = $(LINK)
c_cxx_nr_LINK = $(LINK)
c_cxx_r_LINK = $(LINK)
cxx_c_buffer_state_LINK = $(LINK)
cxx_basic_LINK = $(LINK)
cxx_buffer_stack_LINK = $(LINK)
cxx_buffer_typedef_legacy_LINK = $(LINK)
cxx_legacy_members_LINK = $(LINK)
cxx_multiple_scanners_LINK = $(LINK)
cxx_reject_LINK = $(LINK)
cxx_restart_LINK = $(LINK)
cxx_yyinput_eof_LINK = $(LINK)
cxx_yywrap_i3_LINK = $(LINK)
start_stack_top_cxx_LINK = $(LINK)
state_buf_direct_LINK = $(LINK)
state_buf_multiple_direct_LINK = $(LINK)
cxx_yyunput_member_SOURCES = no_cxx_stub.c
buffer_size_cxx_SOURCES = no_cxx_stub.c
input_failure_cxx_SOURCES = no_cxx_stub.c
cxx_yydecl_yyclass_SOURCES = no_cxx_stub.c
cxx_nodefault_SOURCES = no_cxx_stub.c
cxx_yy_input_SOURCES = no_cxx_stub.c
noyyread_cxx_SOURCES = no_cxx_stub.c
yyterminate_cxx_SOURCES = no_cxx_stub.c
noyypanic_cxx_SOURCES = no_cxx_stub.c
c_cxx_buffer_typedef_legacy_SOURCES = no_cxx_stub.c
c_cxx_nr_SOURCES = no_cxx_stub.c
c_cxx_r_SOURCES = no_cxx_stub.c
cxx_c_buffer_state_SOURCES = no_cxx_stub.c
cxx_basic_SOURCES = no_cxx_stub.c
cxx_buffer_stack_SOURCES = no_cxx_stub.c
cxx_buffer_typedef_legacy_SOURCES = no_cxx_stub.c
cxx_legacy_members_SOURCES = no_cxx_stub.c
cxx_multiple_scanners_SOURCES = no_cxx_stub.c
cxx_reject_SOURCES = no_cxx_stub.c
cxx_restart_SOURCES = no_cxx_stub.c
cxx_yyinput_eof_SOURCES = no_cxx_stub.c
cxx_yywrap_i3_SOURCES = no_cxx_stub.c
start_stack_top_cxx_SOURCES = no_cxx_stub.c
state_buf_direct_SOURCES = no_cxx_stub.c
state_buf_multiple_direct_SOURCES = no_cxx_stub.c
endif
noyyread_SOURCES = noyyread.l
noyyread_r_SOURCES = noyyread_r.l
yyterminate_SOURCES = yyterminate.l
yyterminate_c99_SOURCES = yyterminate_c99.l
noyypanic_SOURCES = noyypanic.l
noyypanic_reentrant_SOURCES = noyypanic_reentrant.l
buf_size_section1_SOURCES = buf_size_section1.l
fatal_error_name_SOURCES = fatal_error_name.l
user_yy_functions_SOURCES = user_yy_functions.l
no_backing_up_SOURCES = no_backing_up.l
no_backing_up_CFLAGS = $(AM_CFLAGS) -Werror=unused-variable
yy_break_SOURCES = yy_break.l
full_8bit_SOURCES = full_8bit.l
eof_continued_SOURCES = eof_continued.l
fast_nul_SOURCES = fast_nul.l
fast_nul_tables_SOURCES = fast_nul_tables.l
bar_eol_SOURCES = bar_eol.l
batch_nul_SOURCES = batch_nul.l
batch_nul_c99_SOURCES = batch_nul_c99.l
nul_ec_c99_SOURCES = nul_ec_c99.l
nul_ec_compressed_c99_SOURCES = nul_ec_compressed_c99.l
nul_ec_go_SOURCES = nul_ec_go.l
nul_meta_ecs_SOURCES = nul_meta_ecs.l
yyinput_buffer_SOURCES = yyinput_buffer.l
yyinput_buffer_c99_SOURCES = yyinput_buffer_c99.l
restart_null_SOURCES = restart_null.l
restart_null_r_SOURCES = restart_null_r.l
restart_null_c99_SOURCES = restart_null_c99.l
restart_empty_string_SOURCES = restart_empty_string.l
restart_empty_string_c99_SOURCES = restart_empty_string_c99.l
restart_string_reject_SOURCES = restart_string_reject.l
restart_string_reject_c99_SOURCES = restart_string_reject_c99.l
realloc_failure_SOURCES = realloc_failure.l
realloc_failure_c99_SOURCES = realloc_failure_c99.l
input_failure_SOURCES = input_failure.l
input_failure_c99_SOURCES = input_failure_c99.l
input_failure_go_SOURCES = input_failure_go.l
buffer_size_SOURCES = buffer_size.l
buffer_size_r_SOURCES = buffer_size_r.l
buffer_size_c99_SOURCES = buffer_size_c99.l
yyinput_eof_SOURCES = yyinput_eof.l
yyinput_eof_r_SOURCES = yyinput_eof_r.l
yyinput_eof_c99_SOURCES = yyinput_eof_c99.l
yytext_input_SOURCES = yytext_input.l
yytext_input_c99_SOURCES = yytext_input_c99.l
unput_input_SOURCES = unput_input.l
input_yyless_SOURCES = input_yyless.l
input_yyless_c99_SOURCES = input_yyless_c99.l
large_tables_SOURCES = large_tables.l
large_tables_CFLAGS = $(AM_CFLAGS) -Werror=overflow
legacy_hooks_SOURCES = legacy_hooks.l
buffer_typedef_legacy_SOURCES = buffer_typedef_legacy.l
echo_override_r_SOURCES = echo_override_r.l
flex_debug_nr_SOURCES = flex_debug_nr_scanner.l flex_debug_nr_main.c
flex_debug_prefix_nr_SOURCES = flex_debug_prefix_nr_scanner.l flex_debug_prefix_nr_main.c
header_nr_SOURCES = header_nr_scanner.l header_nr_main.c
nodist_header_nr_SOURCES = header_nr_scanner.h
header_r_SOURCES = header_r_scanner.l header_r_main.c
nodist_header_r_SOURCES = header_r_scanner.h
include_by_buffer_direct_SOURCES = include_by_buffer.direct.l
include_by_push_direct_SOURCES = include_by_push.direct.l
include_by_reentrant_direct_SOURCES = include_by_reentrant.direct.l
legacy_defines_nr_SOURCES = legacy_defines_nr.l
line_directives_SOURCES = line_directives.l
lineno_generated_SOURCES = lineno_generated.l
lineno_generated.l: lineno_generated.l.in
	grep -n '@LINE@' $^ | sed -e 's%^\([0-9]\+\):.*%\1s/@LINE@/\1/%' | sed -f - $^ > $@.t && mv $@.t $@
long_call_c99_SOURCES = long_call_c99.l
mem_nr_SOURCES = mem_nr.l
mem_r_SOURCES = mem_r.l
mem_c99_SOURCES = mem_c99.l
multiple_scanners_nr_SOURCES = multiple_scanners_nr_main.c multiple_scanners_nr_1.l multiple_scanners_nr_2.l
nodist_multiple_scanners_nr_SOURCES = multiple_scanners_nr_1.h multiple_scanners_nr_2.h
multiple_scanners_r_SOURCES = multiple_scanners_r_main.c multiple_scanners_r_1.l multiple_scanners_r_2.l
nodist_multiple_scanners_r_SOURCES = multiple_scanners_nr_1.h multiple_scanners_nr_2.h
no_input_unput_r_SOURCES = no_input_unput_r.l
prefix_nr_SOURCES = prefix_nr.l
prefix_r_SOURCES = prefix_r.l
prefix_c99_SOURCES = prefix_c99.l
bufsize_const_c99_SOURCES = bufsize_const_c99.l
pthread_pthread_SOURCES = pthread.l
quotes_SOURCES = quotes.l
rescan_nr_direct_SOURCES = rescan_nr.direct.l
rescan_r_direct_SOURCES = rescan_r.direct.l
scan_length_c99_SOURCES = scan_length_c99.l
start_stack_top_SOURCES = start_stack_top.l
start_stack_top_c99_SOURCES = start_stack_top_c99.l
start_stack_top_reentrant_SOURCES = start_stack_top_reentrant.l
start_stack_underflow_SOURCES = start_stack_underflow.l
start_stack_underflow_c99_SOURCES = start_stack_underflow_c99.l
string_nr_SOURCES = string_nr.l
string_r_SOURCES = string_r.l
string_c99_SOURCES = string_c99.l
string_lineno_r_SOURCES = string_lineno_r.l
string_lineno_c99_SOURCES = string_lineno_c99.l
tables_fload_bad_SOURCES = tables_fload_bad.l
tables_verify_bad_SOURCES = tables_verify_bad.l
top_SOURCES = top.l top_main.c
nodist_top_SOURCES = top.h
user_input_r_SOURCES = user_input_r.l
yyextra_nr_SOURCES = yyextra_nr.l
yyextra_c99_SOURCES = yyextra_c99.l
yyextra_value_r_SOURCES = yyextra_value_r.l
yyextra_value_c99_SOURCES = yyextra_value_c99.l
yyreject_implicit_nr_SOURCES = yyreject_implicit_nr.l
yyreject_implicit_r_SOURCES = yyreject_implicit_r.l
yyreject_implicit_c99_SOURCES = yyreject_implicit_c99.l
yywrap_r_i3_SOURCES = yywrap_r.i3.l
scan_length_direct_SOURCES = scan_length.direct.l
state_buf_push_direct_SOURCES = state_buf_push.direct.l

# Normally, automake would distribute files built by flex. Since the
# point of the test suite is to test the files that flex builds, and
# since anyone who has the flex distribution can build a flex binary
# without having a flex binary, we want to not distribute the files
# built by flex in the test suite. The dist-hook target accomplishes
# this goal. It's also handy to have the list of files to clean since
# automake doesn't know about the whacky ways in which we're abusing
# it.

CLEANFILES = \
	alloc_extra_r.c \
	alloc_extra_c99.c \
	bison_nr_parser.c \
	bison_nr_parser.h \
	bison_nr_scanner.c \
	bison_nr_scanner.h \
	bison_yylloc_parser.c \
	bison_yylloc_parser.h \
	bison_yylloc_scanner.c \
	bison_yylloc_scanner.h \
	bison_yylval_parser.c \
	bison_yylval_parser.h \
	bison_yylval_scanner.c \
	bison_yylval_scanner.h \
	at_bol_member.c \
	at_bol_fast.c \
	declared_yyinput.c \
	declared_yyinput_r.c \
	declared_yyunput.c \
	cxx_yyunput_member.cc \
	cxx_yydecl_yyclass.cc \
	cxx_nodefault.cc \
	cxx_yy_input.cc \
	noyyread.c \
	noyyread_r.c \
	noyyread_cxx.cc \
	yyterminate.c \
	yyterminate_cxx.cc \
	yyterminate_c99.c \
	noyypanic.c \
	noyypanic_cxx.cc \
	noyypanic_reentrant.c \
	buf_size_section1.c \
	fatal_error_name.c \
	user_yy_functions.c \
	no_backing_up.c \
	yy_break.c \
	full_8bit.c \
	eof_continued.c \
	fast_nul.c \
	fast_nul_tables.c \
	fast_nul_tables.tables \
	bar_eol.c \
	batch_nul.c \
	batch_nul_c99.c \
	nul_ec_c99.c \
	nul_ec_compressed_c99.c \
	nul_ec_go.c \
	nul_meta_ecs.c \
	yyinput_buffer.c \
	yyinput_buffer_c99.c \
	restart_null.c \
	restart_null_r.c \
	restart_null_c99.c \
	restart_empty_string.c \
	restart_empty_string_c99.c \
	restart_string_reject.c \
	restart_string_reject_c99.c \
	realloc_failure.c \
	realloc_failure_c99.c \
	input_failure.c \
	input_failure_c99.c \
	input_failure_go.c \
	input_failure_cxx.cc \
	buffer_size.c \
	buffer_size_r.c \
	buffer_size_c99.c \
	buffer_size_cxx.cc \
	yyinput_eof.c \
	yyinput_eof_r.c \
	yyinput_eof_c99.c \
	yytext_input.c \
	yytext_input_c99.c \
	unput_input.c \
	input_yyless.c \
	input_yyless_c99.c \
	large_tables.c \
	legacy_hooks.c \
	buffer_typedef_legacy.c \
	c_cxx_buffer_typedef_legacy.cc \
	c_cxx_nr.cc \
	c_cxx_r.cc \
	cxx_c_buffer_state_c.cc \
	cxx_c_buffer_state_c.h \
	cxx_c_buffer_state_cpp.cc \
	cxx_basic.cc \
	cxx_buffer_stack.cc \
	cxx_buffer_typedef_legacy.cc \
	cxx_legacy_members.cc \
	cxx_multiple_scanners_1.cc \
	cxx_multiple_scanners_2.cc \
	cxx_reject.cc \
	cxx_restart.cc \
	cxx_yyinput_eof.cc \
	cxx_yywrap.cc \
	echo_override_r.c \
	flex_debug_nr_scanner.c \
	flex_debug_prefix_nr_scanner.c \
	header_nr_scanner.c \
	header_nr_scanner.h \
	header_r_scanner.c \
	header_r_scanner.h \
	include_by_buffer.direct.c \
	include_by_push.direct.c \
	include_by_reentrant.direct.c \
	legacy_defines_nr.c \
	line_directives.c \
	lineno_generated.c \
	lineno_generated.l \
	long_call_c99.c \
	mem_nr.c \
	mem_r.c \
	mem_c99.c \
	multiple_scanners_nr_1.c \
	multiple_scanners_nr_1.h \
	multiple_scanners_nr_2.c \
	multiple_scanners_nr_2.h \
	multiple_scanners_r_1.c \
	multiple_scanners_r_1.h \
	multiple_scanners_r_2.c \
	multiple_scanners_r_2.h \
	no_input_unput_r.c \
	prefix_nr.c \
	prefix_r.c \
	prefix_c99.c \
	bufsize_const_c99.c \
	pthread.c \
	quotes.c \
	quotes_c99.c \
	scan_length_c99.c \
	rescan_nr.direct.c \
	rescan_r.direct.c \
	scan_length.direct.c \
	start_stack_top.c \
	start_stack_top_c99.c \
	start_stack_top_cxx.cc \
	start_stack_top_reentrant.c \
	start_stack_underflow.c \
	start_stack_underflow_c99.c \
	string_nr.c \
	string_r.c \
	string_c99.c \
	string_c99.c \
	string_lineno_r.c \
	string_lineno_c99.c \
	tables_fload_bad.c \
	tables_fload_bad.tables \
	tables_verify_bad.c \
	tables_verify_bad.tables \
	top.c \
	top.h  \
	user_input_r.c \
	yyextra_nr.c \
	yyextra_c99.c \
	yyextra_value_r.c \
	yyextra_value_c99.c \
	yyreject_implicit_nr.c \
	yyreject_implicit_r.c \
	yyreject_implicit_c99.c \
	yywrap_r.i3.c \
	state_buf.direct.cc \
	state_buf_multiple.direct.cc \
	state_buf_push.direct.c \
	$(RULESET_REMOVABLES)

dist-hook:
	chmod u+w $(distdir) && \
	for file in $(CLEANFILES) ; do \
	chmod u+w $(distdir)/$$file 2>/dev/null; \
	rm -f $(distdir)/$$file; \
	done

EXTRA_DIST = \
	fuzz/fuzz_scanner.c \
	fuzz/fuzz_scanner.h \
	fuzz/nul.l \
	fuzz/reject.l \
	fuzz/run.sh \
	fuzz/scan.l \
	fuzz/seeds/nul \
	fuzz/seeds/tokens \
	fuzz/seeds/words \
	tables_bad.h \
	README \
	testmaker.m4 \
	alloc_extra.txt \
	bison_nr.txt \
	bison_yylloc.txt \
	bison_yylval.txt \
	c_cxx_buffer_typedef_legacy.txt \
	c_cxx_nr.txt \
	c_cxx_r.txt \
	cxx_c_buffer_state.txt \
	cxx_basic.txt \
	cxx_buffer_stack.txt \
	cxx_multiple_scanners.txt \
	cxx_reject.txt \
	cxx_restart.txt \
	cxx_yy_input.txt \
	cxx_yywrap.txt \
	header_nr.txt \
	header_r.txt \
	include_by_buffer.direct.txt \
	include_by_buffer.direct_2.txt \
	include_by_buffer.direct_3.txt \
	include_by_push.direct.txt \
	include_by_push.direct_2.txt \
	include_by_push.direct_3.txt \
	include_by_reentrant.direct.txt \
	include_by_reentrant.direct_2.txt \
	include_by_reentrant.direct_3.txt \
	mem.txt \
	noyyread.txt \
	prefix.txt \
	pthread_1.txt \
	pthread_2.txt \
	pthread_3.txt \
	pthread_4.txt \
	pthread_5.txt \
	rescan_nr.direct.txt \
	rescan_r.direct.txt \
	quotes.txt \
	top.txt \
	yyextra.txt \
	yyextra_value.txt \
	yyreject_implicit.txt \
	array.txt \
	basic.txt \
	bol.txt \
	ccl.txt \
	debug.txt \
	defanchor.txt \
	defaultrule.txt \
	defblank.txt \
	extended.txt \
	fixedtrailing.txt \
	flexname.txt \
	lexcompat.txt \
	lineno.txt \
	lineno_generated.l.in \
	posix.txt \
	posixlycorrect.txt \
	preposix.txt \
	quoteincomment.txt \
	reject.txt \
	tableopts.txt \
	vartrailing.txt \
	yyless.txt \
	yymore.txt \
	yymorearray.txt \
	yymorearraybol.txt \
	yymorearrayless.txt \
	yymorearrayrefill.txt \
	yymorearrayswitch.txt \
	yymorearrayswitchafter.txt \
	yymoreunput.txt \
	yylessbol.txt \
	yylessbol0.txt \
	yyunput.txt \
	state_buf.direct.txt \
	state_buf_multiple.direct.txt \
	state_buf_push.direct.txt \
	$(RULESETS)

dist_noinst_SCRIPTS = \
	ruleset.sh \
	scan_length.h \
	testmaker.sh \
	test-yydecl-gen.sh

dist_check_SCRIPTS = \
	options.cn \
	skel_option.skel \
	m4_injection.inj \
	header_file_error.hfe \
	repeat_count_overflow.rco \
	fallthrough.ft \
	bufsiz.bs \
	flexlexer_header.hdr \
	prefix_odr.odr \
	names_compat.nc \
	quoted_nul.nul \
	line_placement.lp \
	line_filename.lf \
	define_option.def \
	call_arguments.ca \
	option_value.ov \
	yywrap_declaration.ywd \
	outfile_delete.od \
	recursive_definition.rd \
	many_definitions.mdf \
	escape_sequence.esc \
	main_option.mo \
	every_option.eo \
	examples.ex \
	testwrapper-direct.sh \
	testwrapper.sh

pthread_pthread_LDADD = @LIBPTHREAD@

# specify how to process .l files in order to test the flex built by make all

TESTOPTS = -L

FLEX = $(top_builddir)/src/flex$(EXEEXT)

.l.c: 

%.c: %.l $(FLEX)
	$(AM_V_LEX)$(FLEX) $(TESTOPTS) -o $@ $<

.ll.cc:

%.cc: %.ll $(FLEX)
	$(AM_V_LEX)$(FLEX) $(TESTOPTS) -+ -o $@ $<

#want line numbers, so override the default rule
lineno_generated.c: lineno_generated.l
	$(AM_V_LEX)$(FLEX) -o $@ $<

bison_nr_main.$(OBJEXT): bison_nr_parser.h bison_nr_scanner.h
bison_nr_scanner.$(OBJEXT): bison_nr_parser.h
bison_nr_parser.$(OBJEXT): bison_nr_scanner.h

bison_nr_scanner.h: bison_nr_scanner.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

bison_yylloc_main.$(OBJEXT): bison_yylloc_parser.h bison_yylloc_scanner.h
bison_yylloc_scanner.$(OBJEXT): bison_yylloc_parser.h
bison_yylloc_parser.$(OBJEXT): bison_yylloc_scanner.h

bison_yylloc_scanner.h: bison_yylloc_scanner.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

bison_yylval_main.$(OBJEXT): bison_yylval_parser.h bison_yylval_scanner.h
bison_yylval_scanner.$(OBJEXT): bison_yylval_parser.h
bison_yylval_parser.$(OBJEXT): bison_yylval_scanner.h

bison_yylval_scanner.h: bison_yylval_scanner.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

# automake does not support compiling flex scanners output in C as C++
# so we explicitly sayhow, using the .lll suffix for the lex input file

.lll.cc:

%.cc: %.lll $(FLEX)
	$(AM_V_LEX)$(FLEX) $(TESTOPTS) -o $@ $<

cxx_c_buffer_state_main.$(OBJEXT): cxx_c_buffer_state_c.h
cxx_c_buffer_state_flex_first.$(OBJEXT): cxx_c_buffer_state_c.h

cxx_c_buffer_state_c.h: cxx_c_buffer_state_c.cc
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

header_nr_main.$(OBJEXT): header_nr_scanner.h

header_nr_scanner.h: header_nr_scanner.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

header_r_main.$(OBJEXT): header_r_scanner.h

header_r_scanner.h: header_r_scanner.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

multiple_scanners_nr_main.$(OBJEXT): multiple_scanners_nr_1.h multiple_scanners_nr_2.h

multiple_scanners_nr_1.h: multiple_scanners_nr_1.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

multiple_scanners_nr_2.h: multiple_scanners_nr_2.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

multiple_scanners_r_main.$(OBJEXT): multiple_scanners_r_1.h multiple_scanners_r_2.h

multiple_scanners_r_1.h: multiple_scanners_r_1.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

multiple_scanners_r_2.h: multiple_scanners_r_2.c
	@if test ! -f $@; then rm -f $<; else :; fi
	@if test ! -f $@; then $(MAKE) $(AM_MAKEFLAGS) $<; else :; fi

top_main.$(OBJEXT): top.h
top.h: top.c

# Build rules for non-C back ends

## A Go backend would be built like this
# .l.go:
# 
# %.go: %.l $(FLEX)
# 	$(AM_V_LEX)$(FLEX) $(TESTOPTS) -o $@ $<
# 
# .go:
#
# # This is a temporary fake rule for use while the Go back end still
# # actually generates C.
# # We'll replace the CC command with a golang command if Make still
# # doesn't have a builtin rule when the backend is ready.
# 
# %.o: %.go
#	$(CC) $< -o $*_go

# Fuzz the generated scanners for FUZZ_TIME seconds. This needs clang with
# its fuzzer runtime, so it is not part of "make check".
FUZZ_CC = clang
FUZZ_TIME = 60

fuzz: $(FLEX)
	$(SHELL) $(srcdir)/fuzz/run.sh $(FLEX) "$(FUZZ_CC)" $(srcdir) $(FUZZ_TIME)

clean-local:
	rm -rf fuzz.out

.PHONY: fuzz

# Most test productions can be autogenerated from ruleset files, but
# automake has no way to specify such things with a loop in a variable
# (even though make can do such things) and the resultant list is both
# long and unenlightening. And it can be / is generated by a shell
# script, ruleset.sh.

RULESETS = \
	$(srcdir)/array.rules \
	$(srcdir)/basic.rules \
	$(srcdir)/bol.rules \
	$(srcdir)/ccl.rules \
	$(srcdir)/debug.rules \
	$(srcdir)/defanchor.rules \
	$(srcdir)/defaultrule.rules \
	$(srcdir)/defblank.rules \
	$(srcdir)/extended.rules \
	$(srcdir)/fixedtrailing.rules \
	$(srcdir)/flexname.rules \
	$(srcdir)/lexcompat.rules \
	$(srcdir)/lineno.rules \
	$(srcdir)/posix.rules \
	$(srcdir)/posixlycorrect.rules \
	$(srcdir)/preposix.rules \
	$(srcdir)/quoteincomment.rules \
	$(srcdir)/reject.rules \
	$(srcdir)/tableopts.rules \
	$(srcdir)/vartrailing.rules \
	$(srcdir)/yyless.rules \
	$(srcdir)/yymore.rules \
	$(srcdir)/yymorearray.rules \
	$(srcdir)/yymorearraybol.rules \
	$(srcdir)/yymorearrayless.rules \
	$(srcdir)/yymorearrayrefill.rules \
	$(srcdir)/yymorearrayswitch.rules \
	$(srcdir)/yymorearrayswitchafter.rules \
	$(srcdir)/yymoreunput.rules \
	$(srcdir)/yylessbol.rules \
	$(srcdir)/yylessbol0.rules \
	$(srcdir)/yyunput.rules

$(srcdir)/ruleset.am: $(srcdir)/ruleset.sh $(RULESETS)
	( cd $(srcdir) && $(SHELL) ruleset.sh nr r c99 >ruleset.am )
#	( cd $(srcdir) && $(SHELL) ruleset.sh nr r c99 go >ruleset.am )

include $(srcdir)/ruleset.am


