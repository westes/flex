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

/* A symbol table grows as entries are added, so that the chains stay
 * short however many definitions, start conditions or character
 * classes a scanner file holds.  With a fixed number of buckets the
 * chains, and with them the cost of installing each new symbol, grow
 * in proportion to the number of symbols already installed, which
 * makes reading a file with N definitions take O(N^2) comparisons.
 */

struct hash_table {
	struct hash_entry **buckets;
	size_t size;		/* number of buckets, 0 until first use */
	size_t count;		/* number of entries */
};

#define INITIAL_HASH_SIZE 101

static struct hash_table ndtbl;
static struct hash_table sctbl;
static struct hash_table ccltab;


/* declare functions that have forward references */

static int addsym(const char *, const char *, int, struct hash_table *);
static struct hash_entry *findsym (const char *sym,
				   struct hash_table *table);
static size_t hashfunct(const char *, size_t);
static void grow_table (struct hash_table *table);


/* grow_table - double the number of buckets and rehash every entry */

static void grow_table (struct hash_table *table)
{
	size_t new_size = table->size ? table->size * 2 + 1
				      : INITIAL_HASH_SIZE;
	struct hash_entry **new_buckets =
		calloc (new_size, sizeof (struct hash_entry *));
	size_t i;

	if (new_buckets == NULL)
		flexfatal (_("symbol table memory allocation failed"));

	for (i = 0; i < table->size; ++i) {
		struct hash_entry *sym_entry = table->buckets[i];

		while (sym_entry) {
			struct hash_entry *next = sym_entry->next;
			size_t hash_val = hashfunct (sym_entry->name,
						     new_size);

			sym_entry->next = new_buckets[hash_val];
			new_buckets[hash_val] = sym_entry;
			sym_entry = next;
		}
	}

	free (table->buckets);
	table->buckets = new_buckets;
	table->size = new_size;
}


/* addsym - add symbol and definitions to symbol table
 *
 * -1 is returned if the symbol already exists, and the change not made.
 */

static int addsym (const char *sym, const char *str_def, int int_def,
		   struct hash_table *table)
{
	size_t hash_val;
	struct hash_entry *sym_entry;
	struct hash_entry *new_entry;

	if (table->size == 0)
		grow_table (table);

	hash_val = hashfunct (sym, table->size);
	sym_entry = table->buckets[hash_val];

	while (sym_entry) {
		if (!strcmp (sym, sym_entry->name)) {	/* entry already exists */
			return -1;
		}

		sym_entry = sym_entry->next;
	}

	/* Keep the average chain length below one. */
	if (table->count + 1 > table->size) {
		grow_table (table);
		hash_val = hashfunct (sym, table->size);
	}

	/* create new entry */
	new_entry = malloc(sizeof(struct hash_entry));

	if (new_entry == NULL)
		flexfatal (_("symbol table memory allocation failed"));

	new_entry->next = table->buckets[hash_val];
	new_entry->name = xstrdup(sym);
	if (str_def == NULL) {
		new_entry->str_val = NULL;
	} else {
		new_entry->str_val = xstrdup(str_def);
	}
	new_entry->int_val = int_def;

	table->buckets[hash_val] = new_entry;
	++table->count;

	return 0;
}


/* cclinstal - save the text of a character class */

void    cclinstal (char ccltxt[], int cclnum)
{
	/* We don't bother checking the return status because we are not
	 * called unless the symbol is new.
	 */

	(void) addsym(ccltxt, NULL, cclnum, &ccltab);
}


/* ccllookup - lookup the number associated with character class text
 *
 * Returns 0 if there's no CCL associated with the text.
 */

int     ccllookup (char ccltxt[])
{
	return findsym (ccltxt, &ccltab)->int_val;
}


/* findsym - find symbol in symbol table */

static struct hash_entry *findsym (const char *sym,
				   struct hash_table *table)
{
	static struct hash_entry empty_entry = {
		NULL, NULL, NULL, 0,
	};
	struct hash_entry *sym_entry;

	if (table->size == 0)
		return &empty_entry;

	sym_entry = table->buckets[hashfunct (sym, table->size)];

	while (sym_entry) {
		if (!strcmp (sym, sym_entry->name))
			return sym_entry;
		sym_entry = sym_entry->next;
	}

	return &empty_entry;
}

/* hashfunct - compute the hash value for "str" and hash size "hash_size"
 *
 * The hash is the FNV-1a hash of the whole string, reduced modulo
 * the table size only at the end.  Reducing at every step, as the
 * old (hash << 1) + c recurrence did, keeps the value of a short
 * name in a narrow band: the 160,000 names NAME0..NAME159999 landed
 * in only about 700 distinct buckets however large the table was,
 * so growing the table alone could not shorten their chains.
 */

static size_t hashfunct (const char *str, size_t hash_size)
{
	uint64_t hashval = 14695981039346656037ULL;
	size_t locstr = 0;

	while (str[locstr] != '\0') {
		hashval ^= (unsigned char) str[locstr++];
		hashval *= 1099511628211ULL;
	}

	return (size_t) (hashval % hash_size);
}


/* ndinstal - install a name definition */

void    ndinstal (const char *name, char definition[])
{
	if (addsym(name, definition, 0, &ndtbl)) {
		format_synerr (_("name \"%s\" is defined twice"), name);
	}
}


/* ndlookup - lookup a name definition
 *
 * Returns a nil pointer if the name definition does not exist.
 */

char   *ndlookup (const char *nd)
{
	return findsym (nd, &ndtbl)->str_val;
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

			ref = findsym (name, &ndtbl);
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
	struct hash_entry *entry = findsym (nd, &ndtbl);

	return entry->str_val != NULL && nd_recursive (entry);
}

/* nd_reference - the definition named by the {name} reference that takes
 * up the len characters at text, or NULL if they are not a reference to a
 * definition.
 */

static char *nd_reference (const char *text, size_t len)
{
	struct hash_entry *entry;
	char *name;
	size_t i;

	if (len < 3 || text[0] != '{' || text[len - 1] != '}' ||
	    !(isalpha ((unsigned char) text[1]) || text[1] == '_'))
		return NULL;

	for (i = 2; i < len - 1; ++i)
		if (!isalnum ((unsigned char) text[i]) &&
		    text[i] != '_' && text[i] != '-')
			return NULL;

	name = malloc (len - 1);
	if (name == NULL)
		flexfatal (_("symbol table memory allocation failed"));
	memcpy (name, text + 1, len - 2);
	name[len - 2] = '\0';

	entry = findsym (name, &ndtbl);
	free (name);

	return entry->str_val;
}

/* ndbol - does the text of a definition begin with '^', once the {name}
 * references it begins with are expanded?
 *
 * The scanner leaves out the parentheses around a definition that begins
 * with '^', so a definition that begins with a reference to one begins
 * with '^' too.  A chain of references longer than the number of
 * definitions goes round a cycle, so the loop stops there.
 */

int ndbol (const char *text)
{
	size_t steps = 0;

	while (text[0] == '{' && steps++ < ndtbl.count) {
		size_t len = 1;
		char *def;

		while (text[len] != '\0' && text[len] != '}')
			++len;
		if (text[len] != '}' ||
		    (def = nd_reference (text, len + 1)) == NULL)
			break;
		text = def;
	}

	return text[0] == '^';
}

/* nd_escaped - is text[i] escaped, that is, does an odd number of
 * backslashes come before it?
 */

static int nd_escaped (const char *text, size_t i)
{
	size_t backslashes = 0;

	while (backslashes < i && text[i - 1 - backslashes] == '\\')
		++backslashes;

	return backslashes % 2 != 0;
}

/* ndeol - does the text of a definition end with a '$' that is not
 * escaped, once the {name} references it ends with are expanded?
 * See ndbol().
 */

int ndeol (const char *text)
{
	size_t steps = 0;
	size_t len = strlen (text);

	while (len > 0 && text[len - 1] == '}' && steps++ < ndtbl.count) {
		size_t start = len - 1;
		char *def;

		while (start > 0 && text[start - 1] != '{')
			--start;
		if (start == 0)
			break;
		--start;

		/* An escaped '{' does not start a reference. */
		if (nd_escaped (text, start) ||
		    (def = nd_reference (text + start, len - start)) == NULL)
			break;

		text = def;
		len = strlen (text);
	}

	return len > 0 && text[len - 1] == '$' && !nd_escaped (text, len - 1);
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

	if (addsym(str, NULL, lastsc, &sctbl)) {
		format_pinpoint_message (
			/* TRANSLATORS: A "start condition" is a named state
			   of the scanner that turns groups of rules on and
			   off. %s is its name. */
			_("start condition %s declared twice"), str);
	}
	scname[lastsc] = findsym (str, &sctbl)->name;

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
	return findsym (str, &sctbl)->int_val;
}
