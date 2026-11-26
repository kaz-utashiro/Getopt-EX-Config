package App::tt::term;
use v5.14;
use warnings;
use Getopt::EX::Config;
my $config = Getopt::EX::Config->new(debug => 0);
$config->configure('require_order');
our @COMMAND;
sub finalize {
    my($mod, $argv) = @_;
    $config->deal_with($argv, 'debug!');
    @COMMAND = $config->argv;
}
1;
