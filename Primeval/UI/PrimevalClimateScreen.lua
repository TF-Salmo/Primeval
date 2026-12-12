-- Climate screen with Primeval dates. The Gran Colombia and Maya pack swaps in its
-- own version (which includes the normal one): keep that one when it is there.
include("PrimevalDates");
include("ClimateScreen_GranColombia_Maya");
if TabSelectOverview == nil then include("ClimateScreen"); end
