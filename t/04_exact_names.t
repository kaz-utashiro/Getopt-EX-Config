use strict;
use warnings;
use Test::More;
use lib 't/lib';

use Getopt::EX::Loader;
use App::tt::exact;

# The names of module options are taken only in full and with their case

my $config = $App::tt::exact::config;

sub deal {
    my @argv = ('-Mexact', @_, '--', 'file');
    @$config{qw(width fold)} = (0, 0);
    local $SIG{__WARN__} = sub { };
    my $loader = Getopt::EX::Loader->new(BASECLASS => 'App::tt');
    eval { $loader->deal_with(\@argv); 1 } or return $@;
    is_deeply \@argv, [ 'file' ], "@_: arguments";
    undef;
}

is deal('--width=3'), undef, '--width=3';
is $config->{width}, 3, 'width is 3';
is deal('--fold'), undef, '--fold';
is $config->{fold}, 1, 'fold is 1';
is deal('--fold', '--no-fold'), undef, '--no-fold';
is $config->{fold}, 0, 'fold is 0';
is deal('--config', 'width=4'), undef, '--config';
is $config->{width}, 4, 'width is 4';

for my $word (qw(--wid=3 --WIDTH=3 --fo --FOLD --no-fo --conf=width=3)) {
    like deal($word), qr/Option parse error/, "$word is an error";
    is $config->{width}, 0, "$word: width is not set";
    is $config->{fold}, 0, "$word: fold is not set";
}

# "configure" can turn it off
{
    my $config = Getopt::EX::Config->new(width => 0);
    my @argv = ('--wid=3', '--');
    ok eval { $config->configure('auto_abbrev')->deal_with(\@argv, "width=i"); 1 },
	'configure(auto_abbrev)';
    is $config->{width}, 3, 'takes an abbreviation';
}

done_testing;
