package RT::Search::PGroonga;

use strict;
use warnings;
use base 'RT::Search';

=head1 NAME

RT::Search::PGroonga - Fulltext search backend for Request Tracker using PGroonga

=head1 DESCRIPTION

This module integrates PGroonga full-text search with RT5.  
It translates RT’s search terms (e.g. "Content LIKE 'foo'") into PGroonga operators.

=cut

# Map RT fields to DB columns
my %FIELD_MAP = (
    Content  => 'subject',       # ticket subject
    Subject  => 'subject',
    Body     => 'data',          # from Transactions/Attachments
    Comment  => 'data',
);

sub QueryToSQL {
    my ($self, $field, $op, $value) = @_;

    my $column = $FIELD_MAP{$field};
    return unless $column;

    # Normalize value (strip quotes if RT passed them)
    $value =~ s/^['"]|['"]$//g;

    my $sql;

    # Operator mapping
    if ($op =~ /LIKE/i) {
        # Normal full-text search
        $sql = "$column &@ ?";
    }
    elsif ($op =~ /=/i) {
        # Exact match
        $sql = "$column &= ?";
    }
    elsif ($op =~ /MATCHES/i) {
        # Regex search
        $sql = "$column &~ ?";
    }
    elsif ($op =~ /FUZZY/i) {
        # Fuzzy search (finds typos)
        $sql = "$column &^ ?";
    }
    else {
        $RT::Logger->warning("PGroonga: Unsupported operator '$op' on field '$field'");
        return;
    }

    return ($sql, $value);
}

# Allow ordering by relevance score
sub OrderByScore {
    my ($self, $alias, $column) = @_;
    return "pgroonga_score(tableoid, ctid)";
}

1;

__END__

=head1 CONFIGURATION

In RT_SiteConfig.pm:

    Set(%FullTextSearch,
        Enable     => 1,
        Indexed    => 2,   # custom: PGroonga backend
        Module     => 'RT::Search::PGroonga',
    );

=head1 PGROONGA OPERATORS USED

  &@   - match query
  &=   - exact match
  &^   - fuzzy match
  &~   - regex match

=cut
