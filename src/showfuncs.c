/*
 * $Id$
 *
 * Copyright (C) 1993-1999 by Jochen Wiedmann and Marcin Orlowski
 * Copyright (C) 2002-2019 FlexCat Open Source Team
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or (at
 * your option) any later version.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program; if not, write to the Free Software
 * Foundation, Inc., 675 Mass Ave, Cambridge, MA 02139, USA.
 *
 */

#include <stdarg.h>
#include "flexcat.h"
#include "readprefs.h"
#include "globals.h"
#include "utils.h"

/// ShowMessage

/* Prints the header and the message. The line number is ignored by headers
   without a placeholder for it. ScanFile is not set yet if something goes
   wrong before the first file is read. */

static void ShowMessage(const char *header, const char *msg, va_list args)
{
  fprintf(stderr, header, ScanFile != NULL ? ScanFile : "FlexCat", ScanLine);
  putc(' ', stderr);
  vfprintf(stderr, msg, args);
  putc('\n', stderr);
}

///
/// ShowError

/* This shows an error message and quits. */

void ShowError(const char *msg, ...)
{
  va_list args;

  va_start(args, msg);
  ShowMessage(MSG_ERR_ERROR, msg, args);
  va_end(args);

#ifdef AMIGA
  NumberOfWarnings++;
#endif

  MyExit(10);
}

///
/// ShowErrorQuick

/* Same as ShowError but in this case we omit any line number. */

void ShowErrorQuick(const char *msg, ...)
{
  va_list args;

  va_start(args, msg);
  ShowMessage(MSG_ERR_ERROR_QUICK, msg, args);
  va_end(args);

#ifdef AMIGA
  NumberOfWarnings++;
#endif

  MyExit ( 10 );
}

///
/// MemError

/* This shows the 'Memory error' message. */

void MemError(void)
{
  ShowError(MSG_ERR_NOMEMORY);
}

///
/// ShowWarn

/* This shows a warning. */

void ShowWarn(const char *msg, ...)
{
  if(!Quiet)
  {
    va_list args;

    va_start(args, msg);
    ShowMessage(MSG_ERR_WARNING, msg, args);
    va_end(args);
  }

  NumberOfWarnings++;
  GlobalReturnCode = 5;
}

///
/// ShowWarnQuick

/* This shows a warning without line number. */

void ShowWarnQuick(const char *msg, ...)
{
  if(!Quiet)
  {
    va_list args;

    va_start(args, msg);
    ShowMessage(MSG_ERR_WARNING_QUICK, msg, args);
    va_end(args);
  }

  NumberOfWarnings++;
  GlobalReturnCode = 5;
}

///
