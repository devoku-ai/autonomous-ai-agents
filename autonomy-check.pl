#!/usr/bin/perl
# autonomy-check.pl: rate how much autonomy each agent job has earned.
# Perl 5.10 or newer, core modules only. No network, no model calls.
use strict;
use warnings;

my %VERDICTS = map { $_ => 1 } ('not an agent job', 'unbounded', 'autonomous, unwatched',
    'autonomous with a supervisor', 'autonomous, supervised and audited');

sub usage {
    return "Usage: autonomy-check.pl FILE.csv [--only VERDICT]\n";
}

sub yn {
    my ($v, $line, $col) = @_;
    return 1 if $v eq 'yes';
    return 0 if $v eq 'no';
    die "Line $line: $col must be yes or no ($v)\n";
}

sub count {
    my ($v, $line, $col) = @_;
    die "Line $line: $col must be a whole number ($v)\n" unless $v =~ /^\d+$/;
    return $v + 0;
}

# Returns (verdict, fix) for one parsed row.
sub rate {
    my ($r) = @_;
    return ('not an agent job', 'Give it a goal, or call it a script')
        unless $r->{goal};
    my $limits = ($r->{retry_limit} > 0 || $r->{budget_cap}) ? 1 : 0;
    return ('unbounded', 'Set a retry limit or a spend cap before it runs overnight')
        unless $limits;
    return ('autonomous, unwatched', 'Add a supervisor to check it every few minutes')
        if $r->{supervisors} == 0;
    return ('autonomous with a supervisor', 'Keep a run record so someone can audit it')
        unless $r->{run_record};
    return ('autonomous with a supervisor', 'Add a human approval step for the risky action')
        if $r->{risky} && !$r->{approval};
    return ('autonomous, supervised and audited', 'none');
}

sub parse_csv {
    my ($text) = @_;
    my @lines = grep { /\S/ && !/^\s*#/ } split /\r?\n/, $text;
    my $head = shift @lines or die "The file is empty\n";
    my @cols = map { s/^\s+|\s+$//gr } split /,/, $head, -1;
    my @need = qw(name goal retry_limit budget_cap supervisors run_record risky approval);
    for my $n (@need) {
        die "Missing column: $n\n" unless grep { $_ eq $n } @cols;
    }
    my @rows;
    my $line = 1;
    for my $l (@lines) {
        $line++;
        my @c = map { s/^\s+|\s+$//gr } split /,/, $l, -1;
        die "Line $line: expected " . scalar(@cols) . " columns, got " . scalar(@c) . "\n"
            unless @c == @cols;
        my %h;
        @h{@cols} = @c;
        push @rows, {
            name        => $h{name},
            goal        => yn($h{goal}, $line, 'goal'),
            retry_limit => count($h{retry_limit}, $line, 'retry_limit'),
            budget_cap  => yn($h{budget_cap}, $line, 'budget_cap'),
            supervisors => count($h{supervisors}, $line, 'supervisors'),
            run_record  => yn($h{run_record}, $line, 'run_record'),
            risky       => yn($h{risky}, $line, 'risky'),
            approval    => yn($h{approval}, $line, 'approval'),
        };
    }
    return @rows;
}

sub render {
    my ($only, @rows) = @_;
    my @out = ('| Name | Goal | Retry limit | Spend cap | Supervisors | Run record | Verdict | Fix first |',
               '|---|---|---|---|---|---|---|---|');
    for my $r (@rows) {
        my ($v, $fix) = rate($r);
        next if defined $only && $v ne $only;
        push @out, sprintf('| %s | %s | %s | %s | %d | %s | %s | %s |',
            $r->{name}, $r->{goal} ? 'yes' : 'no',
            $r->{retry_limit} ? $r->{retry_limit} : 'none',
            $r->{budget_cap} ? 'yes' : 'no',
            $r->{supervisors}, $r->{run_record} ? 'yes' : 'no', $v, $fix);
    }
    return join("\n", @out) . "\n";
}

sub main {
    my @args = @_;
    my ($file, $only);
    while (@args) {
        my $a = shift @args;
        if ($a eq '--help') { print usage(); return 0; }
        elsif ($a eq '--only') {
            $only = shift @args;
            unless (defined $only && $VERDICTS{$only}) {
                print STDERR "Unknown verdict. Pick one of: " . join(', ', sort keys %VERDICTS) . "\n";
                return 2;
            }
        }
        else { $file = $a; }
    }
    unless (defined $file) { print STDERR usage(); return 2; }
    open(my $fh, '<', $file) or do { print STDERR "Cannot read $file\n"; return 2 };
    my $text = do { local $/; <$fh> };
    close $fh;
    my @rows = eval { parse_csv($text) };
    if ($@) { print STDERR $@; return 2; }
    print render($only, @rows);
    return 0;
}

exit main(@ARGV) unless caller;
1;
