use v5.14;
use warnings;
no warnings 'once';
use Test::More;
use lib 't/lib';

use Getopt::EX::Config;

my $split = sub {
    my @a = @_;
    my($my, $rest) = Getopt::EX::Config::split_argv(\@a);
    [ $my, $rest ];
};

is_deeply $split->(qw(a -- b)), [ [qw(a)], [qw(b)] ], 'plain --';
is_deeply $split->(qw(-- b)), [ [], [qw(b)] ], 'leading -- is not a terminator word';
is_deeply $split->(qw(a b)), [ [], [qw(a b)] ], 'no -- no split';
is_deeply $split->(qw(-Mx a -- b)), [ [], [qw(-Mx a -- b)] ], '-M first: no split';
is_deeply $split->(qw(--- cmd -x -- --- b --)),
    [ [qw(cmd -x --)], [qw(b --)] ], 'leading ---';
is_deeply $split->(qw(---- cmd -- --- ---- b)),
    [ [qw(cmd -- ---)], [qw(b)] ], 'leading ----';
is_deeply $split->(qw(--- ---)), [ [], [] ], 'empty arguments';
eval { $split->(qw(--- cmd -- b)) };
like $@, qr/---: terminator not found/, 'missing terminator is an error';

# deal_with: inner -- survives with require_order / pass_through
for my $conf (qw(require_order pass_through)) {
    my $c = Getopt::EX::Config->new(debug => 0);
    $c->configure($conf);
    my @argv = qw(--- --debug cmd -w 1 -- --- pat file);
    $c->deal_with(\@argv, 'debug!');
    is $c->{debug}, 1, "$conf: option parsed";
    is_deeply [ $c->argv ], [qw(cmd -w 1 --)], "$conf: inner -- kept";
    is_deeply \@argv, [qw(pat file)], "$conf: rest";
}

# Through Getopt::EX::Loader
require Getopt::EX::Loader;
my $run = sub {
    my @argv = @_;
    my $l = Getopt::EX::Loader->new(BASECLASS => 'App::tt');
    $l->deal_with(\@argv);
    [ \@argv, [ @App::tt::term::COMMAND ] ];
};
is_deeply $run->(qw(-Mterm --- cmd -x -- --- pat file)),
    [ [qw(pat file)], [qw(cmd -x --)] ], 'loader: leading ---';
is_deeply $run->(qw(-Mterm --- a -- --- -Mterm b -- pat)),
    [ [qw(pat)], [qw(b)] ], 'loader: next use is back to --';
is_deeply $run->(qw(-Mterm a -- -Mterm --- b -- --- pat)),
    [ [qw(pat)], [qw(b --)] ], 'loader: only the marked use';
is_deeply $run->(qw(-Mterm cmd -x -- pat file)),
    [ [qw(pat file)], [qw(cmd -x)] ], 'loader: plain --';

done_testing;
