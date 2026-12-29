# combineall: combine or convert every file in a directory

`combineall` appends, merges, joins (`joinby`), or converts every file in a folder. It can also stack yearly files whose variable names change from one year to the next.

```stata
combineall using "built/panel", cmethod(append) directory("raw/") map("renames.csv")
```

## Background

`combineall` v1.0.0 was released in April 2011 for folders of files that need to become one dataset. It converts text files (CSV and other delimited formats), Excel, and XML to `.dta`, then combines them by `append`, `merge`, or `joinby`. With `convertonly` it converts the files and stops. `fileid()` adds a variable with each row's source file, `_merge` adds a match-status variable for each file, `prefix()` and `suffix()` name the converted copies, and `tostring` is for sources whose types differ. Without `replace`, the command stops when an output file already exists.

v2.0.0 (2026) keeps those options and requires Stata 16 or later. It reads text with `import delimited`, because `insheet` is deprecated, and reads Excel with `import excel`. It also adds `map()`, for agencies that publish one file per year and change variable names along the way. If a column has one name in 2015 and another by 2020, a plain append stacks unrelated variables.

With `map()`, `combineall` takes the 4-digit year from each filename and sorts the files by year. It applies only the renames whose `[firstyear,lastyear]` window covers that year, generates `int year`, and appends the files into one harmonized panel.

The map CSV is your record of the harmonization decisions. Each renamed variable also has a characteristic, `char varname[source]`, with the original name, source file, and year, so the source is stored in the panel. After stacking, `combineall` prints a harmonization table (each final variable by the years in which it has data) and lists any file where a mapped `oldname` was expected but absent. A missing `oldname` is an error only if you give `strict`.

## Install

```stata
ssc install combineall
```

To install the development version from this repository instead:

```stata
net install combineall, from("https://raw.githubusercontent.com/ericabooth/combineall-stata-public/main/") replace
help combineall
```

## Quick start

The blocks below run as shown in an empty working directory. Stata does not create output folders on demand, so each block first creates the folders it writes into. `capture` lets you rerun a block after its folders exist.

This block appends every `.dta` file in a folder and tags each row with its source:

```stata
capture mkdir "pieces"
capture mkdir "built"

sysuse auto, clear
keep make price mpg
save "pieces/part1.dta", replace
save "pieces/part2.dta", replace

combineall using "built/all.dta", cmethod(append) directory("pieces/") filetype(dta) fileid(srcfile) replace
```

The files in `pieces/` are only read, and `srcfile` is in the combined file.

This block builds two small yearly files whose price column changes name, writes a map, and stacks the files:

```stata
capture mkdir "raw"
capture mkdir "built"

sysuse auto, clear
keep make price mpg
export delimited using "raw/cars_2019.csv", replace
rename price price_usd
export delimited using "raw/cars_2020.csv", replace

file open m using "map.csv", write replace
file write m "oldname,newname,firstyear,lastyear" _n
file write m "price_usd,price,2020," _n
file close m

combineall using "built/cars_panel", cmethod(append) directory("raw/") map("map.csv") replace
use "built/cars_panel.dta", clear
char list price[source]
tabulate year
```

The map row says that from 2020 onward (`firstyear` is 2020 and `lastyear` is blank, so the window is open-ended) `price_usd` is renamed to `price`. The stacked panel has one `price` column across both years, and `char list price[source]` shows where the renamed values came from.

## Main options

| Option | What it does |
|---|---|
| `cmethod(method)` | `append`, `merge`, `joinby`, or `convertonly` (default) |
| `directory(path)` | folder containing the input files (default: working directory) |
| `replace` | overwrite the `using` output file and any kept converted copies (abbreviation `rep`) |
| `filetype(ext)` | extension of the files to read: `csv` (default), `dta`, `txt`, `xlsx`, `xls`, `xml`, or any text extension |
| `fileid(newvar)` | variable containing each observation's source filename |
| `mtype(type)` | merge type: `1:1` (default), `m:m`, `1:m`, `m:1` |
| `mvars(varlist)` | key variables for `merge`/`joinby` (required with those methods; keys must be strings) |
| `_merge` | one match-status variable per file, named `_filestem` |
| `delimiter(char)` | `comma` (default), `tab`, or a character such as `";"` |
| `strictquotes` | skip the stray-quote rule: read delimited text with strict quote binding, without the check or the fallback (see Limits) |
| `prefix()` / `suffix()` | text added before or after the names of converted files |
| `tostring` | convert every variable to string during conversion, using each variable's display format (lossy for numerics; see Limits) |
| `keepconverted` | keep the per-file converted `.dta` copies (implied by `convertonly`) |
| `xmlopts(options)` | options passed to `xmluse` |

## Harmonization options (v2.0.0, `cmethod(append)` only)

| Option | What it does |
|---|---|
| `map(renames.csv)` | the rename map; turns on year extraction, the renames for each year, the `year` variable, the `[source]` characteristics, and the harmonization table |
| `year(spec)` | year extraction: a starting position (`year(14)`) or a regex with a capture group (`year("run_([0-9][0-9][0-9][0-9])")`); default is the first 4-digit run 19xx/20xx |
| `strict` | stop with error 111 when a mapped `oldname` is absent from a covered file (without it, the absence is only reported) |

The map file is a plain CSV with a header row and four columns:

```
oldname,newname,firstyear,lastyear
enroll_cnt,enrollment,,2020
mscore,mathscore,2019,2019
```

Blank `firstyear` or `lastyear` leaves that end of the window open. A row whose `oldname` equals its `newname` checks that the variable is present (useful with `strict`). Matching is exact and case-sensitive. The variable names of text files are read in lower case, as `import delimited` does, so write `oldname` in lower case for them; `.dta` and Excel files keep the case of their names. Keep the map file outside `directory()`, or it will be read as an input.

## Stored results

| Result | Contents |
|---|---|
| `r(n_files)` | number of files converted/combined |
| `r(output)` | path of the combined file (not `convertonly`) |
| `r(n_vars)` | number of variables in the panel, including `year` (`map()` only) |
| `r(n_missing)` | number of expected-but-absent oldname reports (`map()` only) |
| `r(years)` | distinct years stacked, ascending (`map()` only) |

## Limits

- Output goes to the `using` file on disk, and your data in memory are preserved and restored.
- Without `using`, the output is `combineall_output.dta` inside `directory()`. Every option is optional, so a bare `combineall` converts every `.csv` file in the working directory to `.dta` (`cmethod(convertonly)` is assumed).
- Text files: the first row is read as variable names when some column below it contains numbers. When every column is text, `combineall` uses the first row as names when every cell of that row is non-blank text that is not a number. A header-less file whose first row is all text is read the same way, so give such files a header row.
- Appends have used `force` since 2011, so a string/numeric type conflict across files coerces the offending values to missing instead of stopping, and a note names the variable and the file. A variable that has no values in the files read so far takes the type of the next file. This holds under `map()` too, and differs from a bare `append`. Check the harmonization table for unexpected gaps.
- `tostring` is lossy for numerics. The conversion runs as `tostring varname, force replace usedisplayformat`, so each value is written as its display format renders it rather than at full precision: a double with the value 1/3 under the default `%10.0g` becomes the string `.33333333`, and `destring` cannot recover the dropped digits. `tostring`'s own loss-of-information message is not shown. Reserve `tostring` for identifier-like columns whose type differs across files.
- `merge`/`joinby` keys must be strings (the empty master that starts the merge has string keys). Rows with a blank key are kept, and `joinby` needs `unmatched(both)` to be useful.
- Input files are only read, also with `filetype(dta)`. With `convertonly` or `keepconverted`, a copy that would have the name of its own `.dta` source replaces it only when `replace` is given. Use `prefix()` or `suffix()` to keep both.
- `fileid()` stops with r(110) when a file already has a variable of that name with other contents.
- In text files a column of digits is read as a number: `00501` becomes 501, and a whole number with more than about 16 digits is rounded. `convertanything` (SSC) keeps such columns as text.
- Only the first sheet of an Excel workbook is read.
- A file whose extension differs only in case (`B.CSV`) is not read, and a note names it.
- If the run stops with an error, an earlier `using` file stays as it was.
- With `map()`, each file has one year, taken from the filename. Split files that contain multiple years before you run `combineall`. If a file already contains a variable named `year`, the run stops with an error and a hint to rename that variable with a map row.
- Subfolders are not read.
- Delimited text (and the `map()` CSV) is read once with `bindquote(strict)`, so a quoted field may contain the delimiter or a line break and stays one cell. Strict binding also treats one stray unmatched double quote (an inch mark, as in `1,5" screen,10`) as the start of a quoted field, so later rows can fold into one cell with no error. Unless `strictquotes` is given, `combineall` then applies the stray-quote rule below:
  - If no string cell contains a line break, the strict result is kept (one read of the file, nothing printed).
  - Otherwise each cell with a line break is split at its line breaks. A line after the first looks like a data row when it contains at least k-1 delimiters, where k is the number of columns of the strict read and the delimiter is the one set by `delimiter()`. When k <= 2, the line must also start with an id-like token (digits, optionally after up to four letters and a `_` or `-`, such as `17`, `Q12`, `id_003`, or `2024-001`), and the file's first column must contain such values.
  - If any line looks like a data row, `combineall` keeps the default loose result. A warning names the file, the row and column of the strict read where the joined cell starts, and the strict and loose row counts. Every row is kept, but the cell containing the stray quote runs to the end of its line, so repair that line upstream.
  - If none does, the line breaks are genuine multi-line text. The strict result is kept and nothing is printed.

  A file with both a genuine multi-line field and a stray quote gets the warning and the loose result, so the multi-line field is split too. A genuine multi-line field whose later line happens to contain k-1 delimiters (two commas in a three-column file) is also read as a stray quote. Use `strictquotes` for such a file. It applies to every delimited file in the run.

## History and license

combineall v1.0.0: April 2011, Eric A. Booth. v2.0.0: 2026, Eric A. Booth, Sr Researcher, Texas 2036 (eric.a.booth@gmail.com) and Elizabeth Teas, Sr Research Scientist, Far Harbor, LLC (easohns@gmail.com).

MIT. Copyright (c) 2026 Eric A. Booth. See [LICENSE](LICENSE).

## Changes

- **2.0.8** (2026-12-27): when two `map()` rows rename one variable in turn, `char varname[source]` gives its first name. Output names and names of kept copies are compared as the file system compares them, and an unknown option stops `cmethod(convertonly)`.
- **2.0.7** (2026-12-27): rows with a blank key stay in `merge` and `joinby` results. A variable with no values in the files read so far takes the type of the next file. File names may have an apostrophe, and a file name with a macro character stops the run.
- **2.0.6** (2026-12-27): `.dta` input files are only read, unless `keepconverted` or `convertonly` is used with `replace`. The output file is replaced only when the whole run succeeds. Text files in UTF-8 are recognized as such. Notes name variables whose type differs across files, and files whose extension differs only in case.
- **2.0.5** (2026-12-26): `replace` also covers the converted `.dta` copies left in `directory()`; copies that are not kept are written to a temporary file.
- **2.0.4** (2026-12-08): delimited files and `map()` files that have a header row and no data rows are read. A `map()` file without its header row stops with r(198) and a message that names the missing columns. With `map()` and `tostring`, `year` stays numeric. The help file says more about `filetype(dta)`, `replace`, and `merge`.
- **2.0.3** (2026-11-09): a text file whose columns are all text keeps its header row as variable names, so `map()` renames apply to it. `rep` abbreviates `replace`.
- **2.0.2** (2026-11-09): a quoted field in a delimited file or a `map()` CSV may contain line breaks, and the stray-quote rule under Limits checks such files. New `strictquotes` option.
- **2.0.0** (2026): Stata 16 engine, and a harmonization layer for `cmethod(append)` with `map()`, `year()`, `strict`, source tags in `char varname[source]`, and a variable-by-year table.
- **1.0.0** (April 2011): first release.

## Companion book

`combineall` is used in Chapters 3, 4, and 6 of:

Booth, E. A., and E. Teas. January 2027. *Applied Program Evaluation Using Stata:
A Practical Workflow from Data to Deliverables*. Austin, TX: Applied Evidence Press.
<https://ericabooth.github.io/applied-evaluation-stata/>
