Updated Dec 18 2026


# Introduction

These notes are for work on the Embark8 Ruby on Rails project.

Embark8 is a sample demo site that I use as a template for many projects which require
a "backend" web site for data administration, or for a website whose primary purpose is
data management.

The site is primarily an example of how to use `gw_gems3` to build this type of site.


# Objective

In a previous project the website was updated to run on Ruby 3.4, Rails 8.1, MySQL 8,
and the gw_gems3 code.

At this stage the objective is to keep this site updated in conjunction with changes
made to gw_gems3 as put into practice on either this site or two Northwind websites
which should be referenced in the Claude context.


# Background

- `m8Src/` is the Rails application.
- The remaining top level folders are for my support file use.


## gwGems

There should be a `gwGems` folder referenced for the project. This is the original source
code of custom gems written by me for my projects.

In another project, there was a significant exercise to update Ruby libraries into the
`gwGems/gw_gems3/` collection. During that update we updated a couple of websites in
parallel as a means to test the gems. A key objective in that exercise was to remember
what would be necessary to update additional website which used older versions of what
are now the `gw_gems3/` ("gems3") files.

In `gwGems/GwGemRefc/` we exported claude project memories, change logs, and other
data to help projects like this one update the site from using `lib/gw-gems/` files
to using the gems3 (the actual installed gems, not the source files).

At this stage, I want to limit changes to the gem3 files primarily to bug fixes or
security fixes. However, in the course of updating Embark8, I don recognize that we
may discover something that requires changing gems3, so if something appears important,
go ahead raise what you find.

We may need to refer to the current code of the Northwind websites: `nwWebsite/` ("nwWeb")
and `nwBackweb/` ("nwBk"), but no changes to these sites are allowed without explicit
permission each time.


## Northwind Websites

The intent at this point (Dec 2026) is to reference the current code of the Norwthdind
websites: `nwWebsite/` and `nwBackweb/`, but no changes to these sites are allowed without
explicit permission each time.


# Working Rules

Never run git commands (except non-altering, readonly commands you use to discover
historical facts). All git commits, push, amend, rebase, and others like them
are to be made manually by a human.



# Code Format

Generally follow well known ruby community preferences for code formatting as the baseline.

After that take not of my style, and emulate it as closely as you can (use the above
referenced files and sites as examples).

The following rules take precedence over general community formatting (some may or
may not conflict with general community rules).

Use two empty lines between functions.


# Source Code Banners

Insert or update the following banner at the top of the file with one blank line after the
banner.

```
#============================================================================================
#
# (c) 2006-[THIS_YEAR] Greg Willits. All rights reserved.
#
#============================================================================================
```

Insert the following banner above the first public method definition, with each line indented
2 spaces, and two blank lines after the banner.

```
#============================================================================================
#
#! - Public API
#! -
#============================================================================================
```

Insert the following banner above the first private method definition, with each line indented
2 spaces, and two blank lines after the banner.

```
#============================================================================================
#
#! - Private API
#! -
#============================================================================================
private
```

Optionally, or when directed to create a "group banner", insert the following banner above a
group of method definitions which are related and distinct in purpose from other methods, with
each line indented 2 spaces, and two blank lines after the banner.

```
#--------------------------------------------------------------------------------------------
#
#! - [GROUP_NAME]
#
#--------------------------------------------------------------------------------------------
```

