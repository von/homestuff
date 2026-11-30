#!/usr/bin/env python3
"""Clean up email addresses in pastebuffer

Result will be unique email addresses on one line separated by commas."""

import argparse
import itertools
import re
import sys

# Kudos: https://stackoverflow.com/a/8022584/197789
EMAIL_ADDRESS_RE = re.compile(r"([\w\.\-]+@\w+\.\w+)")

def make_argparser():
    """Return arparse.ArgumentParser instance"""
    parser = argparse.ArgumentParser(
        description=__doc__,  # printed with -h/--help
        # Don't mess with format of description
        formatter_class=argparse.RawDescriptionHelpFormatter,
        # To have --help print defaults with trade-off it changes
        # formatting, use: ArgumentDefaultsHelpFormatter
    )
    # Only allow one of debug/quiet mode
    verbosity_group = parser.add_mutually_exclusive_group()
    verbosity_group.add_argument("-d", "--debug",
                                 action='store_true', default=False,
                                 help="Turn on debugging")
    verbosity_group.add_argument("-q", "--quiet",
                                 action="store_true", default=False,
                                 help="run quietly")
    parser.add_argument("--version", action="version", version="%(prog)s 1.0")
    # parser.add_argument("args", metavar="args", type=str, nargs="+",
    #                     help="some extra arguments")
    return parser


def main(argv=None):
    parser = make_argparser()
    args = parser.parse_args(argv if argv else sys.argv[1:])

    # Rest of main() here
    lines = sys.stdin.readlines()
    # Split any comma-separated addresses
    # Kudos:
    # https://www.geeksforgeeks.org/python/split-elements-of-a-list-in-python/
    # https://stackoverflow.com/a/953097/197789
    addresses = itertools.chain.from_iterable([line.split(',') for line in lines])
    # Clean up extra whitespace
    addresses = [a.strip() for a in addresses]
    # And remove anything that doesn't look like an email address
    addresses = filter(lambda a: EMAIL_ADDRESS_RE.search(a), addresses)
    addresses = [EMAIL_ADDRESS_RE.search(a).group(1) for a in addresses]
    # Remove duplicates
    # Kudos: https://stackoverflow.com/a/7961390/197789
    addresses = list(set(addresses))
    # And sort
    addresses.sort()
    # And join into comma-separated list and print
    print(",".join(addresses))
    return(0)


if __name__ == "__main__":
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        sys.exit(1)
