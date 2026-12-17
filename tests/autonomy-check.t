use strict;
use warnings;
use Test::More;
use FindBin qw($Bin);
require "$Bin/../autonomy-check.pl";

sub row {
    my %r = (name => 'x', goal => 1, retry_limit => 4, budget_cap => 1, supervisors => 1,
             run_record => 1, risky => 0, approval => 0, @_);
    return \%r;
}

is((main::rate(row(goal => 0)))[0], 'not an agent job', 'no goal');
is((main::rate(row(retry_limit => 0, budget_cap => 0)))[0], 'unbounded', 'no limits');
is((main::rate(row(retry_limit => 0)))[0], 'autonomous, supervised and audited', 'spend cap alone counts as a limit');
is((main::rate(row(budget_cap => 0)))[0], 'autonomous, supervised and audited', 'retry limit alone counts as a limit');
is((main::rate(row(supervisors => 0)))[0], 'autonomous, unwatched', 'no supervisor');
is((main::rate(row(run_record => 0)))[1], 'Keep a run record so someone can audit it', 'missing run record');
is((main::rate(row(risky => 1)))[1], 'Add a human approval step for the risky action', 'risky without approval');
is((main::rate(row(risky => 1, approval => 1)))[0], 'autonomous, supervised and audited', 'risky with approval');
is((main::rate(row()))[0], 'autonomous, supervised and audited', 'full set');
is((main::rate(row(supervisors => 2)))[0], 'autonomous, supervised and audited', 'stacked supervisors');

my $good = "name,goal,retry_limit,budget_cap,supervisors,run_record,risky,approval\na,yes,4,yes,1,yes,no,no\n";
my @rows = main::parse_csv($good);
is(scalar @rows, 1, 'parses one row');

eval { main::parse_csv("name,goal\na,yes\n") };
like($@, qr/Missing column: retry_limit/, 'missing column');
eval { main::parse_csv($good . "b,maybe,4,yes,1,yes,no,no\n") };
like($@, qr/Line 3: goal must be yes or no \(maybe\)/, 'bad yes or no');
eval { main::parse_csv($good . "b,yes,four,yes,1,yes,no,no\n") };
like($@, qr/Line 3: retry_limit must be a whole number/, 'bad number');
eval { main::parse_csv($good . "b,yes,4,yes,1,yes,no\n") };
like($@, qr/Line 3: expected 8 columns, got 7/, 'short row');

my $table = main::render('unbounded', main::parse_csv($good . "z,yes,0,no,0,no,no,no\n"));
like($table, qr/\| z \|/, '--only keeps the matching row');
unlike($table, qr/\| a \|/, '--only drops the others');

done_testing;
