{smcl}
{* *! version 2.0.8  27dec2026}{...}
{viewerjumpto "Syntax" "combineall##syntax"}{...}
{viewerjumpto "Description" "combineall##description"}{...}
{viewerjumpto "Main options" "combineall##engine"}{...}
{viewerjumpto "Harmonization options" "combineall##harmon"}{...}
{viewerjumpto "The map file" "combineall##mapfile"}{...}
{viewerjumpto "Stored results" "combineall##results"}{...}
{viewerjumpto "Examples" "combineall##examples"}{...}
{viewerjumpto "Remarks and limits" "combineall##remarks"}{...}
{hline}
help for {hi:combineall}{right:v2.0.8}
{hline}

{title:Title}

{p2colset 5 20 22 2}{...}
{p2col :{cmd:combineall} {hline 2}}Combine (append, merge, or joinby) or convert every file in a directory, with optional harmonization of variable names across yearly files{p_end}
{p2colreset}{...}


{marker syntax}{...}
{title:Syntax}

{p 8 16 2}
{cmd:combineall} [{cmd:using} {it:filename}] [{cmd:,} {it:options}]

{pstd}
{it:filename} names the combined output dataset ({cmd:.dta} may be given or
omitted).  If {cmd:using} is omitted, output goes to
{cmd:combineall_output.dta} inside {cmd:directory()}.  All options are
optional.  Typed by itself, {cmd:combineall} converts every
{cmd:.csv} file in the working directory to {cmd:.dta}.

{synoptset 24 tabbed}{...}
{synopthdr:main options}
{synoptline}
{syntab:core}
{synopt :{cmdab:cmeth:od(}{it:method}{cmd:)}}combine method: {cmd:append}, {cmd:merge}, {cmd:joinby}, or {cmd:convertonly} (the default){p_end}
{synopt :{cmdab:d:irectory(}{it:path}{cmd:)}}folder containing the files to combine or convert; default is the working directory{p_end}
{synopt :{cmdab:rep:lace}}overwrite the {cmd:using} output file and any kept converted copies{p_end}
{synopt :{cmdab:keep:converted}}keep the per-file converted {cmd:.dta} copies; implied by {cmd:cmethod(convertonly)}{p_end}

{syntab:combine (append/merge/joinby)}
{synopt :{cmdab:mt:ype(}{it:type}{cmd:)}}{help merge} type: {cmd:1:1} (default), {cmd:m:m}, {cmd:1:m}, or {cmd:m:1}{p_end}
{synopt :{cmdab:mvar:s(}{it:varlist}{cmd:)}}key variables for {cmd:merge} or {cmd:joinby}; required with those methods{p_end}
{synopt :{cmd:_merge}}create one match-status variable per combined file, named {cmd:_}{it:filestem}{p_end}
{synopt :{it:other options}}any other option of {help append}, {help merge}, or {help joinby}{p_end}

{syntab:file handling}
{synopt :{cmdab:file:type(}{it:ext}{cmd:)}}extension of the input files: {cmd:csv} (default), {cmd:dta}, {cmd:txt}, {cmd:xlsx}, {cmd:xls}, {cmd:xml}, or any text extension{p_end}
{synopt :{cmdab:fileid:(}{it:newvar}{cmd:)}}create {it:newvar} containing each observation's source filename{p_end}
{synopt :{cmdab:delim:iter(}{it:char}{cmd:)}}{cmd:comma} (default), {cmd:tab}, or a delimiter character such as {cmd:";"}{p_end}
{synopt :{cmdab:strictq:uotes}}keep strict quote binding and skip the stray-quote rule, with no fallback{p_end}
{synopt :{cmdab:pre:fix(}{it:string}{cmd:)}}{it:string} added to the beginning of each converted filename{p_end}
{synopt :{cmdab:suf:fix(}{it:string}{cmd:)}}{it:string} added to the end of each converted filename{p_end}
{synopt :{cmdab:tostr:ing}}{help tostring} every variable during conversion, using each variable's display format (lossy for numerics){p_end}
{synopt :{cmdab:xml:opts(}{it:options}{cmd:)}}options passed to {help xmluse} when {cmd:filetype(xml)}{p_end}
{synoptline}

{synoptset 24 tabbed}{...}
{synopthdr:harmonization options (v2.0.0; cmethod(append) only)}
{synoptline}
{synopt :{cmd:map(}{it:filename}{cmd:)}}CSV rename map with columns {it:oldname,newname,firstyear,lastyear}; turns on harmonization{p_end}
{synopt :{cmdab:y:ear(}{it:spec}{cmd:)}}how to extract the year from each filename: a starting position or a regular expression; default is the first 4-digit run 19{it:xx}/20{it:xx}{p_end}
{synopt :{cmd:strict}}stop with an error, instead of a report, when a mapped {it:oldname} is absent from a file its window covers{p_end}
{synoptline}


{marker description}{...}
{title:Description}

{pstd}
{cmd:combineall} combines every file of one type in a directory into a single
dataset.  Text files ({cmd:csv}, {cmd:txt}, and any other delimited extension),
Excel files ({cmd:xlsx}/{cmd:xls}), and XML files are first converted to {cmd:.dta},
and native {cmd:.dta} files are used directly.  The files are then combined by
{help append}, {help merge}, or {help joinby}.  With
{cmd:cmethod(convertonly)}, the files are converted and not combined.  The
first version of {cmd:combineall} (v1.0.0) is from 2011.  Its options are
unchanged, and {opt strictquotes} was added to them in v2.0.2.

{pstd}
v2.0.0 added options that harmonize variable names across yearly files under
{cmd:cmethod(append)}.  Use them when an agency publishes one file per year and
changes variable names along the way.  If a column has one name in 2015 and
another by 2020, a plain append stacks unrelated variables.  With {cmd:map()},
{cmd:combineall} takes the 4-digit year from each filename and sorts the files
by year.  It applies only the renames whose {it:[firstyear,lastyear]} window
covers that year, generates {cmd:int year}, and appends the files into one
harmonized panel.

{pstd}
The map CSV is your record of the harmonization decisions.  Each renamed
variable also has a {help char:characteristic}, {cmd:char}
{it:varname}{cmd:[source]}, with the original name, source file, and year, so
the source is stored in the panel.  After stacking, {cmd:combineall} prints a
harmonization table (each final variable by the years in which it has data) and
lists any file where a mapped {it:oldname} covered by the window was absent.  A
missing {it:oldname} is an error only if you specify {cmd:strict}.


{marker engine}{...}
{title:Main options}

{dlgtab:core options}

{phang}
{opt cmethod(method)} sets the combine method: {cmd:append}, {cmd:merge},
{cmd:joinby}, or {cmd:convertonly}.  The default, {cmd:convertonly},
converts each file to {cmd:.dta} in {cmd:directory()} and combines nothing.

{phang}
{opt directory(path)} names the folder containing the input files.  The default
is the current working directory.  When the output is saved in this
folder, an input file whose name, without its extension, matches the
{cmd:using} file's name is skipped with a note, so the output is not read as an
input on a second run.  If you name the output after one of the inputs in this
folder, that input is left out and, if it is a {cmd:.dta} file and you add
{opt replace}, overwritten.  An output name that differs from the name of a {cmd:.dta}
input only in case stops the run with error 602 where the file system treats
the two as one file (macOS and Windows).

{pmore}
Files are read in the order in which Stata lists the folder, which can differ
between computers.  {opt map()} sorts them by year.  A file name that Stata
would change when it expands macros ({cmd:$} before a letter, an underscore, or
a brace, or any backtick) stops the run with error 198.

{phang}
{opt replace} overwrites the {cmd:using} output file.  Without it,
{cmd:combineall} does not overwrite an existing output; it stops with error 198
({cmd:cmethod(convertonly)} writes no output file, so it does not check for one).
{opt replace} also covers the converted copies that {opt keepconverted} and
{cmd:cmethod(convertonly)} leave in {cmd:directory()}: if a {cmd:.dta} file of the
same name exists there and {opt replace} is not given, {cmd:combineall} stops with
error 602 before it writes anything.  A copy never replaces another input
file or the combined file, with or without {opt replace}.

{phang}
{opt keepconverted} keeps the converted {cmd:.dta} copies (named
{it:prefix}{it:filestem}{it:suffix}{cmd:.dta}) after combining.  Without it,
the copies are temporary files, and the input files are only read.  Under
{cmd:filetype(dta)}, use {cmd:prefix()} or {cmd:suffix()} with
{opt keepconverted}: a copy that would have the name of its own source file
replaces that file when {opt replace} is given.  {cmd:cmethod(convertonly)}
implies {cmd:keepconverted}.  In v1.0.0 the two had to be specified together.

{dlgtab:combine (append/merge/joinby) options}

{phang}
{opt mtype(type)} sets the {help merge} type: {cmd:1:1} (the default),
{cmd:m:m}, {cmd:1:m}, or {cmd:m:1}.

{phang}
{opt mvars(varlist)} names the key variables for {cmd:merge} or {cmd:joinby}
and is required with those methods.  {cmd:combineall} starts from an empty
dataset whose key variables are strings, so the keys must be strings in every
input file.  See {help combineall##remarks:Remarks and limits}.

{phang}
{opt _merge} creates one match-status variable per combined file, named
{cmd:_}{it:filestem} (with {cmd:gen()} for {cmd:merge} and {cmd:_merge()} for
{cmd:joinby}).  The file stems must therefore be valid in variable names.

{phang}
Any other option of {help append}, {help merge}, or {help joinby} is passed to
that command, for example {cmd:unmatched(both)} for {cmd:joinby}.
{cmd:cmethod(convertonly)} accepts no other options.  Option names that
{cmd:combineall} uses itself are not passed on: {cmd:replace} always means
overwrite the {cmd:using} output, so {cmd:merge}'s {cmd:update replace} reaches
{help merge} as {cmd:update} alone.  Because the merge starts from an empty
dataset, {cmd:merge}'s {cmd:keep(match)} leaves no rows.  Filter on the
{cmd:_}{it:filestem} match variables afterward instead.

{dlgtab:file-handling options}

{phang}
{opt filetype(ext)} sets which files are read, by extension.  A file whose
extension differs only in upper or lower case, such as {cmd:B.CSV}, is not
read, and a note names it.  Hidden {cmd:._} files and Excel {cmd:~$} lock files
are skipped.

{pmore}
{cmd:csv} (default), {cmd:txt}, {cmd:raw}, {cmd:out}, {cmd:log}, and any
unrecognized extension are read with {help import delimited} and
{cmd:bindquote(strict)}, so a quoted field that contains a line break, such as
a free-text survey answer, stays in one cell (v2.0.1 and earlier split such a
field into extra rows).  See {opt strictquotes} for the stray-quote rule.

{pmore}
The first row of a text file is read as variable names when some column below
it contains numbers.  When every column is text, {help import delimited} cannot
distinguish names from data on its own.  {cmd:combineall} then uses the first
row as variable names when every cell of that row is non-blank text that is not
a number (v2.0.2 and earlier named such columns {cmd:v1}, {cmd:v2}, ... and
kept the header as the first observation).  A text file with no header row
whose first row is all text is read the same way, so give it a header row.

{pmore}
{cmd:xlsx} and {cmd:xls} files are read with {help import excel}
({cmd:firstrow}), {cmd:xml} files with {help xmluse}, and {cmd:dta} files with
{help use}.  (v1.0.0 used {cmd:insheet} and read {cmd:xls} as text.)

{phang}
{opt fileid(newvar)} creates {it:newvar} containing each observation's
source filename, for example {cmd:enr_2019.csv}.  If a file already has a
variable of that name with other contents, {cmd:combineall} stops with r(110).

{phang}
{opt delimiter(char)} sets the text delimiter: {cmd:comma} (default),
{cmd:tab}, or a character such as {cmd:";"}.

{phang}
{opt strictquotes} reads each delimited text file with {cmd:bindquote(strict)}
and skips the stray-quote rule described below, so there is no check and no
fallback to loose binding.  It applies to every delimited file in the run and
to the {cmd:map()} CSV.

{pstd}
The stray-quote rule applies to delimited text and to the {cmd:map()} CSV.
Each file is read once with {cmd:bindquote(strict)}, so a quoted field may
contain the delimiter or a line break and stays one cell.  Strict binding also
treats one unmatched double quote, such as the inch mark in
{cmd:1,5" screen,10}, as the start of a quoted field, so later rows can fold
into one cell with no error.  Unless {opt strictquotes} is given,
{cmd:combineall} checks the strict result:

{p 8 10 2}
o  If no string cell contains a line break, the strict result is kept.  The
file is read once and nothing is printed.{p_end}
{p 8 10 2}
o  Otherwise each cell that contains a line break is split at its line breaks.
A line after the first {it:looks like a data row} when it contains at least
{it:k}-1 delimiters, where {it:k} is the number of columns of the strict read
and the delimiter is the one set by {opt delimiter()}.  If {it:k} <= 2 then the
line must also start with an id-like token (digits, optionally after up to four
letters and a {cmd:_} or {cmd:-}, such as {cmd:17}, {cmd:Q12}, {cmd:id_003}, or
{cmd:2024-001}), and the first column of the file must contain such
values.{p_end}
{p 8 10 2}
o  If any line looks like a data row, {cmd:combineall} reads the file again with
the default loose binding and keeps that result.  A warning names the file, the
row and column of the strict read where the joined cell starts, and the strict
and loose row counts.  Every row is kept, but the cell that contains the stray
quote runs to the end of its line, so correct that line in the source
file.{p_end}
{p 8 10 2}
o  If no line looks like a data row, the line breaks are genuine multi-line
text, such as a free-text survey answer.  The strict result is kept and nothing
is printed.{p_end}

{pstd}
A file with both a genuine multi-line field and a stray quote gets the warning
and the loose result, so the multi-line field is split too.  Correct the stray
quote in the source file.  A genuine multi-line field whose later line happens
to contain {it:k}-1 delimiters (for example, a second line with two commas in a
three-column file) is also read as a stray quote.  Specify {opt strictquotes}
for such a file.

{phang}
{opt prefix(string)} and {opt suffix(string)} add text before and after the
names of the converted files.  Use them when a converted copy would otherwise
have the name of an existing file.  Periods are removed from both.

{phang}
{opt tostring} converts every variable to string during conversion, for files
whose types differ across sources.  The conversion is lossy for numeric
variables.  Each variable is passed to {help tostring:tostring}
{it:varname}{cmd:, force replace usedisplayformat}, so a value is written as
its display format renders it, not at full numeric precision.  A double with
the value 1/3 under the default {cmd:%10.0g} format becomes the string {cmd:.33333333},
and {help destring} cannot recover the digits that were dropped.  A variable
that contains whole numbers only and has a general format keeps every digit, so
a ten-digit id is written in full.  {cmd:force} allows the lossy conversion to
proceed, and {cmd:tostring}'s own loss-of-information message is not shown.
Use {opt tostring} for identifier-like columns whose storage type differs
across files, not for measured quantities that you intend to analyze at full
precision.

{phang}
{opt xmlopts(options)} passes options to {help xmluse}, for example
{cmd:xmlopts(doctype(excel) firstrow)}.


{marker harmon}{...}
{title:Harmonization options (v2.0.0)}

{pstd}
These options require {cmd:cmethod(append)}; any other method stops with error
198.  {cmd:year()} and {cmd:strict} also require {cmd:map()}.

{phang}
{opt map(filename)} names the rename map, a CSV file described under
{help combineall##mapfile:The map file} below.  {cmd:map()} turns on year
extraction, sorting by year, the renames for each year, the {cmd:year}
variable, the {cmd:[source]} characteristics, and the harmonization table.  A
map that contains only the header row adds {cmd:year} and renames nothing.

{phang}
{opt year(spec)} controls year extraction from each filename (extension
excluded).  By default the first 4-digit run beginning 19 or 20 is used, so
{cmd:tapr_2019_campus.csv} yields 2019.  To override the default, specify one
of the following:{p_end}
{phang2}{it:a number} is a 1-based starting position.  {cmd:year(14)} reads 4
characters starting at position 14 of the filename.{p_end}
{phang2}{it:anything else} is treated as a regular expression
(ICU/{help ustrregexm} syntax).  If it contains a capture group, group 1 is
the year.  Otherwise the whole match is the year.  Example:
{cmd:year("run_([0-9][0-9][0-9][0-9])")}.{p_end}

{phang}
{opt strict} stops the run with error 111 when a mapped {it:oldname} is absent
from a file its window covers, instead of reporting it.  Use it when every file
whose year is covered by a window must contain that {it:oldname}.


{marker mapfile}{...}
{title:The map file}

{pstd}
The map is a CSV with a header row and four columns:{p_end}

{p 8 8 2}{cmd:oldname,newname,firstyear,lastyear}{p_end}
{p 8 8 2}{cmd:enroll_cnt,enrollment,,2020}{p_end}
{p 8 8 2}{cmd:mscore,mathscore,2019,2019}{p_end}

{pstd}
In files whose year falls inside {it:[firstyear,lastyear]}, each row renames
{it:oldname} to {it:newname}.  A blank {it:firstyear} or {it:lastyear} leaves
that end open, so the first row above renames {cmd:enroll_cnt} to
{cmd:enrollment} in files through 2020.  Rows apply in the order of the map
file.  Once an {it:oldname} is renamed in a file, later rows naming the same
{it:oldname} are skipped for that file.  A row whose {it:oldname} equals its
{it:newname} checks that the variable is present (useful with {cmd:strict}).

{pstd}
Matching is exact and case-sensitive.  The variable names of text files are
read in lower case, as {help import delimited} does, so write {it:oldname} in
lower case for them.  {cmd:.dta} and Excel files keep the case of their names.
Keep the map file outside {cmd:directory()} (or use a different extension than
{cmd:filetype()}), or it will be read as an input file.


{marker results}{...}
{title:Stored results}

{pstd}{cmd:combineall} stores in {cmd:r()}:{p_end}
{synoptset 16 tabbed}{...}
{synopt :{cmd:r(n_files)}}number of files converted/combined{p_end}
{synopt :{cmd:r(output)}}path of the combined file (not {cmd:convertonly}){p_end}
{synopt :{cmd:r(n_vars)}}number of variables in the panel, including {cmd:year} ({cmd:map()} only){p_end}
{synopt :{cmd:r(n_missing)}}number of expected-but-absent oldname reports ({cmd:map()} only){p_end}
{synopt :{cmd:r(years)}}distinct years stacked, ascending ({cmd:map()} only){p_end}
{p2colreset}{...}


{marker examples}{...}
{title:Examples}

{pstd}
Each block below builds its own input files from {help sysuse:sysuse auto},
creates the folders it writes into, and runs as shown in an empty working
directory.  Stata does not create directories on demand, so a {help mkdir}
precedes every block that writes into a subdirectory.  {cmd:capture} lets you
rerun a block after its folders exist.

{pstd}Convert every CSV file in a folder to {cmd:.dta}, with converted copies
named {cmd:z}{it:name}{cmd:.dta}:{p_end}

{phang2}{cmd:. capture mkdir "raw"}{p_end}
{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. keep make price mpg}{p_end}
{phang2}{cmd:. export delimited using "raw/cars_2019.csv", replace}{p_end}
{phang2}{cmd:. export delimited using "raw/cars_2020.csv", replace}{p_end}
{phang2}{cmd:. combineall, cmethod(convertonly) directory("raw/") prefix(z) replace}{p_end}

{pstd}Append every {cmd:.dta} file in a folder and tag each row with its source
file:{p_end}

{phang2}{cmd:. capture mkdir "pieces"}{p_end}
{phang2}{cmd:. capture mkdir "built"}{p_end}
{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. keep make price mpg}{p_end}
{phang2}{cmd:. save "pieces/part1.dta", replace}{p_end}
{phang2}{cmd:. save "pieces/part2.dta", replace}{p_end}
{phang2}{cmd:. combineall using "built/all.dta", cmethod(append) directory("pieces/") filetype(dta) fileid(srcfile) replace}{p_end}

{pstd}Merge every file on a string key, with one match-status variable per
file.  The key must be a string in every input file:{p_end}

{phang2}{cmd:. capture mkdir "keys"}{p_end}
{phang2}{cmd:. capture mkdir "built"}{p_end}
{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. gen str3 campusid = string(_n, "%03.0f")}{p_end}
{phang2}{cmd:. keep campusid price}{p_end}
{phang2}{cmd:. save "keys/prices.dta", replace}{p_end}
{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. gen str3 campusid = string(_n, "%03.0f")}{p_end}
{phang2}{cmd:. keep campusid mpg}{p_end}
{phang2}{cmd:. save "keys/mileage.dta", replace}{p_end}
{phang2}{cmd:. combineall using "built/wide.dta", cmethod(merge) directory("keys/") filetype(dta) mvars(campusid) _merge replace}{p_end}

{pstd}Stack yearly files with a rename map.  This block builds two small yearly
files whose price column changes name, writes a map, and stacks the files.  The
column is {cmd:price} in the 2019 file and {cmd:price_usd} in the 2020 file,
and the map renames it back to {cmd:price}:{p_end}

{phang2}{cmd:. capture mkdir "raw"}{p_end}
{phang2}{cmd:. capture mkdir "built"}{p_end}
{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. keep make price mpg}{p_end}
{phang2}{cmd:. export delimited using "raw/cars_2019.csv", replace}{p_end}
{phang2}{cmd:. rename price price_usd}{p_end}
{phang2}{cmd:. export delimited using "raw/cars_2020.csv", replace}{p_end}

{phang2}{cmd:. file open m using "map.csv", write replace}{p_end}
{phang2}{cmd:. file write m "oldname,newname,firstyear,lastyear" _n}{p_end}
{phang2}{cmd:. file write m "price_usd,price,2020," _n}{p_end}
{phang2}{cmd:. file close m}{p_end}

{phang2}{cmd:. combineall using "built/cars_panel", cmethod(append) directory("raw/") map("map.csv") replace}{p_end}
{phang2}{cmd:. use "built/cars_panel.dta", clear}{p_end}
{phang2}{cmd:. char list price[source]}{p_end}
{phang2}{cmd:. tabulate year}{p_end}

{pstd}Read the year when it is not the first 4-digit run in the filename.  By
default {cmd:combineall} would read 2020 from {cmd:batch2020run_2019.csv}, but
2020 is part of the batch identifier.  A starting position and a regular
expression both give 2019:{p_end}

{phang2}{cmd:. capture mkdir "pos"}{p_end}
{phang2}{cmd:. capture mkdir "built"}{p_end}
{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. keep make price mpg}{p_end}
{phang2}{cmd:. export delimited using "pos/batch2020run_2019.csv", replace}{p_end}

{phang2}{cmd:. file open m using "posmap.csv", write replace}{p_end}
{phang2}{cmd:. file write m "oldname,newname,firstyear,lastyear" _n}{p_end}
{phang2}{cmd:. file write m "price,price_usd,2019,2019" _n}{p_end}
{phang2}{cmd:. file close m}{p_end}

{phang2}{cmd:. combineall using "built/p", cmethod(append) directory("pos/") map("posmap.csv") year(14) replace}{p_end}
{phang2}{cmd:. combineall using "built/p", cmethod(append) directory("pos/") map("posmap.csv") year("run_([0-9][0-9][0-9][0-9])") replace}{p_end}

{pstd}Stop when a mapped variable is absent.  A map row whose {it:oldname}
equals its {it:newname} checks that the variable is present.  With
{cmd:strict}, a file whose year the window covers but which lacks that variable
stops the run with error 111 instead of being reported:{p_end}

{phang2}{cmd:. capture mkdir "contract"}{p_end}
{phang2}{cmd:. capture mkdir "built"}{p_end}
{phang2}{cmd:. sysuse auto, clear}{p_end}
{phang2}{cmd:. keep make price mpg}{p_end}
{phang2}{cmd:. export delimited using "contract/cars_2021.csv", replace}{p_end}

{phang2}{cmd:. file open cm using "contractmap.csv", write replace}{p_end}
{phang2}{cmd:. file write cm "oldname,newname,firstyear,lastyear" _n}{p_end}
{phang2}{cmd:. file write cm "price,price,," _n}{p_end}
{phang2}{cmd:. file close cm}{p_end}

{phang2}{cmd:. combineall using "built/contract", cmethod(append) directory("contract/") map("contractmap.csv") strict replace}{p_end}


{marker remarks}{...}
{title:Remarks and limits}

{pstd}
{cmd:combineall} writes the combined dataset to disk, and your data in memory
are preserved and restored.  Load the combined dataset with {cmd:use}
afterward.

{pstd}
Appends have used {cmd:force} since 2011.  A variable that is string in one
file and numeric in another is therefore coerced (the offending values become
missing) and the run does not stop with an error.  This holds under {cmd:map()}
too.  A note names each such variable and its file.  A variable that has no
values in the files read so far takes the type of the next file, so no values
are lost.  Check the harmonization table for unexpected gaps.

{pstd}
To avoid the coercion, you can import everything as strings with {cmd:tostring}
and then apply {help destring}, but that conversion is itself lossy.
{cmd:tostring} is run with {cmd:usedisplayformat}, so a numeric value is
written as its display format renders it, and the digits beyond it are lost
before you run {cmd:destring} (see {help combineall##engine:tostring} above).
Do this only for identifier-like columns.

{pstd}
The keys for {cmd:merge} and {cmd:joinby} must be strings.  {cmd:combineall}
starts from an empty dataset whose key variables are strings, so a numeric key
in the input files stops the first merge with a type mismatch (r(106)).
Convert keys to string in the sources, or combine with {cmd:cmethod(append)}
and reshape afterward.

{pstd}
{cmd:joinby} needs {cmd:unmatched(both)}.  The empty starting dataset matches
nothing, so a plain {cmd:joinby} drops everything.  {cmd:combineall} removes
the placeholder row of the starting dataset before saving.

{pstd}
Input files are only read, also under {cmd:filetype(dta)}.  To change
{cmd:.dta} files in place, use {cmd:cmethod(convertonly)} or {opt keepconverted}
with {opt replace} and no {cmd:prefix()} or {cmd:suffix()}.

{pstd}
In text files, a column of digits is read as a number, so {cmd:00501} becomes
501, and a whole number with more than about 16 digits is rounded.
{helpb convertanything} (SSC) keeps such columns as text.

{pstd}
Only the first sheet of an Excel workbook is read.

{pstd}
When files define a value label of the same name differently, the definition
from the first file is kept, as with {help append}.

{pstd}
With {cmd:map()}, each file has one year, taken from the filename.  Split files
that contain multiple years before you run {cmd:combineall}.  A file that
already contains a variable named {cmd:year} stops the run with an error and a
hint to rename that variable with a map row.

{pstd}
If the run stops with an error, the {cmd:using} file is not written, and an
earlier {cmd:using} file stays as it was.

{pstd}
Subdirectories are not read, and filenames whose stems are not valid in the
{cmd:_merge} variable names are not yet handled.


{title:Companion book}

{pstd}
{cmd:combineall} is used in Chapters 3, 4, and 6 of:{p_end}

{phang}
Booth, E. A., and E. Teas.  January 2027.
{it:Applied Program Evaluation Using Stata: A Practical Workflow from Data to}
{it:Deliverables}.  Austin, TX: Applied Evidence Press.
{browse "https://ericabooth.github.io/applied-evaluation-stata/"}{p_end}


{title:Authors}

{pstd}
Eric A. Booth, Sr Researcher, Texas 2036 {break}
eric.a.booth@gmail.com {break}

{pstd}
Elizabeth Teas, Sr Research Scientist, Far Harbor, LLC {break}
easohns@gmail.com {break}

{pstd}
combineall v1.0.0 was first released in April 2011; v2.0.0 (2026) added
the harmonization options.  MIT-licensed.

{title:Also see}

{p 4 8 2}On-line: help for {help append}, {help merge}, {help joinby},
{help import delimited}, {help import excel}, {help xmluse}, {help char},
{help use}{p_end}
