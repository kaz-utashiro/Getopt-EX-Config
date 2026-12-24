package App::tt::exact;

use strict;
use warnings;
use Getopt::EX::Config;

our $config = Getopt::EX::Config->new(
    width => 0,
    fold  => 0,
);

sub finalize {
    my($mod, $argv) = @_;
    $config->deal_with($argv, "width=i", "fold!");
}

1;
