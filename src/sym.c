/* sym - symbol table routines */

/* SPDX-License-Identifier: BSD-3-Clause-flex */

/*  Copyright (c) 1990 The Regents of the University of California. */
/*  All rights reserved. */

/*  This code is derived from software contributed to Berkeley by */
/*  Vern Paxson. */

/*  The United States Government has rights in this work pursuant */
/*  to contract no. DE-AC03-76SF00098 between the United States */
/*  Department of Energy and the University of California. */

/*  This file is part of flex. */

/*  Redistribution and use in source and binary forms, with or without */
/*  modification, are permitted provided that the following conditions */
/*  are met: */

/*  1. Redistributions of source code must retain the above copyright */
/*     notice, this list of conditions and the following disclaimer. */
/*  2. Redistributions in binary form must reproduce the above copyright */
/*     notice, this list of conditions and the following disclaimer in the */
/*     documentation and/or other materials provided with the distribution. */

/*  Neither the name of the University nor the names of its contributors */
/*  may be used to endorse or promote products derived from this software */
/*  without specific prior written permission. */

/*  THIS SOFTWARE IS PROVIDED ``AS IS'' AND WITHOUT ANY EXPRESS OR */
/*  IMPLIED WARRANTIES, INCLUDING, WITHOUT LIMITATION, THE IMPLIED */
/*  WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR */
/*  PURPOSE. */

#include "flexdef.h"

/* Variables for symbol tables:
 * sctbl - start-condition symbol table
 * ndtbl - name-definition symbol table
 * ccltab - character class text symbol table
 */

struct hash_entry {
	struct hash_entry *next;
	char   *name;
	char   *str_val;
	int     int_val;
};

typedef struct hash_entry **hash_table;

#define NAME_TABLE_HASH_SIZE 101
#define START_COND_HASH_SIZE 101
#define CCL_HASH_SIZE 101

static struct hash_entry *ndtbl[NAME_TABLE_HASH_SIZE] = {NULL};
static struct hash_entry *sctbl[START_COND_HASH_SIZE] = {NULL};
static struct hash_entry *ccltab[CCL_HASH_SIZE] = {NULL};


/* declare functions that have forward references */

static int addsym(const char *, const char *, int, hash_table, size_t);
static struct hash_entry *findsym (const char *sym, hash_table table,
				   size_t table_size);
static size_t hashfunct(const char *, size_t);


/* addsym - add symbol and definitions to symbol table
 *
 * -1 is returned if the symbol already exists, and the change not made.
 */

static int addsym (const char *sym, const char *str_def, int int_def, hash_table table, size_t table_size)
{
	size_t hash_val = hashfunct (sym, table_size);
	struct hash_entry *sym_entry = table[hash_val];
	struct hash_entry *new_entry;

	while (sym_entry) {
		if (!strcmp (sym, sym_entry->name)) {	/* entry already exists */
			return -1;
		}

		sym_entry = sym_entry->next;
	}

	/* create new entry */
	new_entry = malloc(sizeof(struct hash_entry));

	if (new_entry == NULL)
		flexfatal (_("symbol table memory allocation failed"));

	new_entry->next = table[hash_val];
	new_entry->name = xstrdup(sym);
	if (str_def == NULL) {
		new_entry->str_val = NULL;
	} else {
		new_entry->str_val = xstrdup(str_def);
	}
	new_entry->int_val = int_def;

	table[hash_val] = new_entry;

	return 0;
}


/* cclinstal - save the text of a character class */

void    cclinstal (char ccltxt[], int cclnum)
{
	/* We don't bother checking the return status because we are not
	 * called unless the symbol is new.
	 */

	(void) addsym(ccltxt, NULL, cclnum, ccltab, CCL_HASH_SIZE);
}


/* ccllookup - lookup the number associated with character class text
 *
 * Returns 0 if there's no CCL associated with the text.
 */

int     ccllookup (char ccltxt[])
{
	return findsym (ccltxt, ccltab, CCL_HASH_SIZE)->int_val;
}


/* findsym - find symbol in symbol table */

static struct hash_entry *findsym (const char *sym, hash_table table, size_t table_size)
{
	static struct hash_entry empty_entry = {
		NULL, NULL, NULL, 0,
	};
	struct hash_entry *sym_entry =

		table[hashfunct (sym, table_size)];

	while (sym_entry) {
		if (!strcmp (sym, sym_entry->name))
			return sym_entry;
		sym_entry = sym_entry->next;
	}

	return &empty_entry;
}

/* hashfunct - compute the hash value for "str" and hash size "hash_size" */

static size_t hashfunct (const char *str, size_t hash_size)
{
	size_t hashval;
	size_t locstr;

	hashval = 0;
	locstr = 0;

	while (str[locstr] != '\0') {
		hashval = (hashval << 1) + (unsigned char) str[locstr++];
		hashval %= hash_size;
	}

	return hashval;
}


/* ndinstal - install a name definition */

void    ndinstal (const char *name, char definition[])
{
	if (addsym(name, definition, 0, ndtbl, NAME_TABLE_HASH_SIZE)) {
		format_synerr (_("name \"%s\" is defined twice"), name);
	}
}


/* ndlookup - lookup a name definition
 *
 * Returns a nil pointer if the name definition does not exist.
 */

char   *ndlookup (const char *nd)
{
	return findsym (nd, ndtbl, NAME_TABLE_HASH_SIZE)->str_val;
}


/* States of a definition in the check for recursion, kept in int_val. */
#define ND_UNCHECKED 0
#define ND_IN_PROGRESS 1
#define ND_OK 2
#define ND_RECURSIVE 3

/* nd_skip_class - return the index just past the bracket expression that
 * starts at text[i], which is the '['.
 */

static size_t nd_skip_class (const char *text, size_t i)
{
	++i;
	if (text[i] == '^')
		++i;
	if (text[i] == ']')	/* a first ']' is an ordinary member */
		++i;

	while (text[i] != '\0' && text[i] != ']') {
		if (text[i] == '\\' && text[i + 1] != '\0')
			i += 2;
		else if (text[i] == '[' && text[i + 1] == ':') {
			i += 2;
			while (text[i] != '\0' &&
			       !(text[i] == ':' && text[i + 1] == ']'))
				++i;
			if (text[i] != '\0')
				i += 2;
		}
		else
			++i;
	}

	return text[i] == '\0' ? i : i + 1;
}

/* nd_recursive - does expanding this definition ever need itself?
 *
 * Looks through the text of the definition for {name} references, leaving
 * out what the scanner would not expand: escaped characters, quoted
 * strings and bracket expressions.  A reference to a name that is not
 * defined is not our concern; the scanner reports it when it expands it.
 */

static int nd_recursive (struct hash_entry *entry)
{
	const char *text = entry->str_val;
	size_t i = 0;
	int recursive = 0;

	if (entry->int_val == ND_OK)
		return 0;
	if (entry->int_val == ND_IN_PROGRESS || entry->int_val == ND_RECURSIVE)
		return 1;

	entry->int_val = ND_IN_PROGRESS;

	while (!recursive && text[i] != '\0') {
		if (text[i] == '\\' && text[i + 1] != '\0')
			i += 2;
		else if (text[i] == '"') {
			++i;
			while (text[i] != '\0' && text[i] != '"')
				i += (text[i] == '\\' && text[i + 1] != '\0') ? 2 : 1;
			if (text[i] != '\0')
				++i;
		}
		else if (text[i] == '[')
			i = nd_skip_class (text, i);
		else if (text[i] == '{' &&
			 (isalpha ((unsigned char) text[i + 1]) || text[i + 1] == '_')) {
			size_t len = 1;
			char *name;
			struct hash_entry *ref;

			while (isalnum ((unsigned char) text[i + 1 + len]) ||
			       text[i + 1 + len] == '_' || text[i + 1 + len] == '-')
				++len;

			if (text[i + 1 + len] != '}') {
				++i;
				continue;
			}

			name = malloc (len + 1);
			if (name == NULL)
				flexfatal (_("symbol table memory allocation failed"));
			memcpy (name, text + i + 1, len);
			name[len] = '\0';

			ref = findsym (name, ndtbl, NAME_TABLE_HASH_SIZE);
			free (name);

			if (ref->str_val != NULL && nd_recursive (ref))
				recursive = 1;

			i += len + 2;
		}
		else
			++i;
	}

	entry->int_val = recursive ? ND_RECURSIVE : ND_OK;
	return recursive;
}

/* ndrecursive - does the name's definition refer to itself, directly or
 * through other definitions?  Such a definition would be expanded for
 * ever.  A name that is not defined is not recursive.
 */

int ndrecursive (const char *nd)
{
	struct hash_entry *entry = findsym (nd, ndtbl, NAME_TABLE_HASH_SIZE);

	return entry->str_val != NULL && nd_recursive (entry);
}


/* scextend - increase the maximum number of start conditions */

void    scextend (void)
{
	current_max_scs += MAX_SCS_INCREMENT;

	++num_reallocs;

	scset = reallocate_integer_array (scset, current_max_scs);
	scbol = reallocate_integer_array (scbol, current_max_scs);
	scxclu = reallocate_array(scxclu, current_max_scs,
		sizeof(char));
	sceof = reallocate_array(sceof, current_max_scs, sizeof(char));
	scname = reallocate_char_ptr_array (scname, current_max_scs);
}


/* scinstal - make a start condition */

void    scinstal (const char *str, bool sc_is_exclusive)
{

	if (++lastsc >= current_max_scs)
		scextend ();

	if (addsym(str, NULL, lastsc, sctbl, START_COND_HASH_SIZE)) {
		format_pinpoint_message (
			/* TRANSLATORS: A "start condition" is a named state
			   of the scanner that turns groups of rules on and
			   off. %s is its name. */
			_("start condition %s declared twice"), str);
	}
	scname[lastsc] = sctbl[hashfunct(str, START_COND_HASH_SIZE)]->name;

	scset[lastsc] = mkstate (SYM_EPSILON);
	scbol[lastsc] = mkstate (SYM_EPSILON);
	scxclu[lastsc] = sc_is_exclusive ? 1 : 0;
	sceof[lastsc] = false;
}


/* sclookup - lookup the number associated with a start condition
 *
 * Returns 0 if no such start condition.
 */

int     sclookup (const char *str)
{
	return findsym (str, sctbl, START_COND_HASH_SIZE)->int_val;
}
