# QuadFuck

## A brainfuck interpreter for Linux written in pure x86_64 assembly

### Building from source
- Clone the repo.
- Run `make`.
- An executable will be created at `build/quadfuck` and its checksum `build/quadfuck.sha256`
- Run `make verify` to verify integrity of the executable

### Running
- The interpreter requests one positional argument for the filename to run.
- For errors, look at the last error code (`$?` in bash, `$env.LAST_EXIT_CODE` in nu) and the error message.
- Table of error messages and codes:

| Message | Exit Code | Cause |
| :-- | :-- | :-- |
| Did not receive enough arguments | 1 | Did not receive the required filename as a positional argument |
| Error in opening file | 2 | File does not exist |
| Error in reading file | 21 | Path entered is a directory |
| Error in program execution | 1 | Any error in the program source code itself |
