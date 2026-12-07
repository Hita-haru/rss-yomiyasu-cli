# RSS-Yomiyasu-CLI
## Description
This is simple RSS reader with readable format for the CLI.
## Dependencies
The following software is required separately to run this program.
- curl
- python3
- gum (Optional)
## Help
```Bash
Usage: rssyomiyasu <URL> [OPTION]
RSS reader with readable format
        -h      --help          display this help and exit
        -n                      output without using gum
        -l <LIMIT>              maximum number of records to display(default:5)
Examples:
        rssyomiyasu https://example.com
        rssyomiyasu https://example.com -n
        rssyomiyasu --help
```
## How to use
1. Have the URL of the RSS feed you want to subscribe to ready.
1. Download this software, extract `rssyomiyasu.sh`, place it in a location of your choice, and open a terminal in that directory.
1. Install the software listed under “Dependencies.” (If it’s already installed, you don’t need to do this.)
1. Specify the command options. If you haven’t installed gum, use the `-n` option; if you want to change the number of items displayed, use `-l` followed by a number.
1. Run the command: `./rssyomiyasu.sh <URL> [OPTION]`