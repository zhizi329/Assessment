#!/usr/bin/env perl
use strict;
use warnings;

my ($file, $label) = @ARGV;
die "Usage: basic_assembly_stats.pl <assembly.fna[.gz]> <label>\n" unless defined $file && defined $label;

my $fh;
if ($file =~ /\.gz$/) {
    open($fh, "-|", "gzip", "-cd", $file) or die "Cannot read $file with gzip: $!\n";
} else {
    open($fh, "<", $file) or die "Cannot read $file: $!\n";
}

my @lengths;
my $current = 0;
my $total = 0;
my $gc = 0;
my $n_bases = 0;

while (my $line = <$fh>) {
    chomp $line;
    if ($line =~ /^>/) {
        if ($current > 0) {
            push @lengths, $current;
            $current = 0;
        }
        next;
    }
    next if $line eq "";
    my $len = length($line);
    $current += $len;
    $total += $len;
    my $gc_line = $line;
    $gc += ($gc_line =~ tr/GgCc//);
    my $n_line = $line;
    $n_bases += ($n_line =~ tr/Nn//);
}
push @lengths, $current if $current > 0;
close $fh;

my $contigs = scalar @lengths;
my $largest = 0;
for my $len (@lengths) {
    $largest = $len if $len > $largest;
}

my @sorted = sort { $b <=> $a } @lengths;
my $half = $total / 2;
my $running = 0;
my $n50 = 0;
my $l50 = 0;
for my $len (@sorted) {
    $running += $len;
    $l50++;
    if ($running >= $half) {
        $n50 = $len;
        last;
    }
}

my $gc_percent = $total ? 100 * $gc / $total : 0;
my $n_percent = $total ? 100 * $n_bases / $total : 0;

printf "%s\t%s\t%d\t%d\t%d\t%d\t%d\t%.2f\t%d\t%.4f\n",
    $label, $file, $contigs, $total, $largest, $n50, $l50,
    $gc_percent, $n_bases, $n_percent;
