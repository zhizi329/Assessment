#!/usr/bin/env perl
use strict;
use warnings;

my ($file, $label) = @ARGV;
die "Usage: basic_fastq_stats.pl <fastq.gz> <label>\n" unless defined $file && defined $label;

open(my $fh, "-|", "gzip", "-cd", $file) or die "Cannot read $file with gzip: $!\n";

my $reads = 0;
my $bases = 0;
my $gc = 0;
my $n_bases = 0;
my $min_len;
my $max_len = 0;
my $qual_sum = 0;
my $qual_chars = 0;

while (1) {
    my $header = <$fh>;
    last unless defined $header;
    my $seq = <$fh>;
    my $plus = <$fh>;
    my $qual = <$fh>;
    die "Malformed FASTQ near read " . ($reads + 1) . " in $file\n"
        unless defined $seq && defined $plus && defined $qual;

    chomp($seq, $qual);
    my $len = length($seq);
    $reads++;
    $bases += $len;
    $min_len = $len if !defined $min_len || $len < $min_len;
    $max_len = $len if $len > $max_len;

    my $gc_seq = $seq;
    $gc += ($gc_seq =~ tr/GgCc//);
    my $n_seq = $seq;
    $n_bases += ($n_seq =~ tr/Nn//);

    for my $char (split //, $qual) {
        $qual_sum += ord($char) - 33;
        $qual_chars++;
    }
}
close $fh;

my $mean_len = $reads ? $bases / $reads : 0;
my $gc_percent = $bases ? 100 * $gc / $bases : 0;
my $mean_phred = $qual_chars ? $qual_sum / $qual_chars : 0;

printf "%s\t%s\t%d\t%d\t%.2f\t%d\t%d\t%.2f\t%d\t%.2f\n",
    $label, $file, $reads, $bases, $mean_len, ($min_len // 0), $max_len,
    $gc_percent, $n_bases, $mean_phred;
