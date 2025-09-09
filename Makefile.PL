use inc::Module::Install;

name 'RT-Extension-PGroongaSearch';
all_from 'lib/RT/Search/PGroonga.pm';

# requires 'RT::Extension::MandatoryOnTransition';
# test_requires 'Test::More';

RTx 'RT-Extension-PGroongaSearch';

WriteAll;

