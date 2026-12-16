# prepare datasets for analysis, also putting them into "anonymized"
# form for sharing with the public



using CSV, DataFrames
using Pipe


# input and output directories
indir = "../rawdata"
outdir = "../data"


# read in csv files
ppcme = CSV.read("$indir/ambiguity_PPCME2_1506.csv", DataFrame)
plaeme = CSV.read("$indir/ambiguity_PLAEME_1506.csv", DataFrame)
pceec = CSV.read("$indir/PCEEC2_ambiguity_1500_1506.csv", DataFrame)
pcmep = CSV.read("$indir/PCMEP_ambiguity_0207.csv", DataFrame)


# rename columns and factor levels so that corpora are consistent

# ppcme
#rename!(ppcme, :AG_headN_lemmaME => :lemma_AG)
rename!(ppcme, :AG_infl_pron => :lemma_AG)
#rename!(ppcme, :REC_headN_lemmaME => :lemma_REC)
rename!(ppcme, :REC_infl_pron => :lemma_REC)
rename!(ppcme, :AG_infl => :infl_AG)
rename!(ppcme, :REC_infl => :infl_REC)

# plaeme
rename!(plaeme, :AG_infl => :infl_AG)
rename!(plaeme, :REC_infl => :infl_REC)
rename!(plaeme, :AG_infl_pron => :lemma_AG)
rename!(plaeme, :REC_infl_pron => :lemma_REC)
rename!(plaeme, :year => :mean_date)
replace!(plaeme.construction, "pc" => "PC")
replace!(plaeme.construction, "doc" => "DOC")

# pceec
rename!(pceec, :year => :mean_date)
rename!(pceec, :cat => :construction)
rename!(pceec, :inf_AG => :infl_AG)
rename!(pceec, :inf_REC => :infl_REC)
rename!(pceec, :aglemma => :lemma_AG)
rename!(pceec, :reclemma => :lemma_REC)
rename!(pceec, :id => :sentence_id)
replace!(pceec.construction, "pc" => "PC")
replace!(pceec.construction, "doc" => "DOC")

# pcmep
rename!(pcmep, :year => :mean_date)
rename!(pcmep, :cat => :construction)
rename!(pcmep, :inf_AG => :infl_AG)
rename!(pcmep, :inf_REC => :infl_REC)
rename!(pcmep, :aglemma => :lemma_AG)
rename!(pcmep, :reclemma => :lemma_REC)
rename!(pcmep, :id => :sentence_id)
replace!(pcmep.infl_AG, "NP" => "PN")
replace!(pcmep.infl_REC, "NP" => "PN")
replace!(pcmep.construction, "pc" => "PC")
replace!(pcmep.construction, "doc" => "DOC")


# add text IDs
function textider(x)
    match(r"\(ID\s+([^\d]+)", x).captures[1]
end
#transform!(pceec, :sentence_id => (id -> textider.(id)) => :text_id)
transform!(pcmep, :sentence_id => (id -> textider.(id)) => :text_id)


# add corpus identifiers
ppcme.corpus .= "PPCME2"
plaeme.corpus .= "PLAEME"
pceec.corpus .= "PCEEC2"
pcmep.corpus .= "PCMEP"


# classify tokens (clauses) according to agent and recipient type
function tokentyper(a,b)
    if a == "nom" && b == "nom"
        return "nom"
    elseif a != "nom" && b != "nom"
        return "pron"
    else
        return "mixed"
    end
end

transform!(ppcme, [:pron_AG, :pron_REC] => ((a,b) -> tokentyper.(a,b)) => :tokentype)
transform!(plaeme, [:AG_pron, :REC_pron] => ((a,b) -> tokentyper.(a,b)) => :tokentype)
transform!(pceec, [:agtype, :rectype] => ((a,b) -> tokentyper.(a,b)) => :tokentype)
transform!(pcmep, [:agtype, :rectype] => ((a,b) -> tokentyper.(a,b)) => :tokentype)


tokentyper_single(a) = a .!= "nom" ? "pron" : "nom"

transform!(ppcme, :pron_AG => (a -> tokentyper_single.(a)) => :tokentype_AG)
transform!(ppcme, :pron_REC => (a -> tokentyper_single.(a)) => :tokentype_REC)

transform!(plaeme, :AG_pron => (a -> tokentyper_single.(a)) => :tokentype_AG)
transform!(plaeme, :REC_pron => (a -> tokentyper_single.(a)) => :tokentype_REC)

transform!(pceec, :agtype => (a -> tokentyper_single.(a)) => :tokentype_AG)
transform!(pceec, :rectype => (a -> tokentyper_single.(a)) => :tokentype_REC)

transform!(pcmep, :agtype => (a -> tokentyper_single.(a)) => :tokentype_AG)
transform!(pcmep, :rectype => (a -> tokentyper_single.(a)) => :tokentype_REC)


# determine the "form" (pronoun lemma when headword is pronoun;
# otherwise inflectional suffix)
for df in [ppcme, plaeme, pceec, pcmep]
    df.form_AG = ifelse.(df.infl_AG .== "pron", df.lemma_AG, df.infl_AG)
    df.form_REC = ifelse.(df.infl_REC .== "pron", df.lemma_REC, df.infl_REC)
end


# unify verb lemma information
ppcme_lemmatizer(a, b) = a == "yeven" || b == "yeven" ? "give" : "not-give"
plaeme_lemmatizer(a) = a == "yeven" ? "give" : "not-give"
pceec_lemmatizer(a) = a == "give" ? "give" : "not-give"

function pcmep_lemmatizer(a)
    if ismissing(a)
        return "not-give"
    elseif a == "yeven"
        return "give"
    else
        return "not-give"
    end
end

transform!(ppcme, [:V_lemma, :V_lemma_nonfin] => ((a, b) -> ppcme_lemmatizer.(a, b))  => :verb_lemma)
transform!(plaeme, :verb_lemma => (a -> plaeme_lemmatizer.(a)) => :verb_lemma)
transform!(pceec, :vblemma => (a -> pceec_lemmatizer.(a)) => :verb_lemma)
transform!(pcmep, :vblemma => (a -> pcmep_lemmatizer.(a)) => :verb_lemma)


ppcme.raw_verb_lemma = ppcme.V_lemmaPDE
plaeme.raw_verb_lemma = plaeme.verb_lemmaPDE
pceec.raw_verb_lemma = pceec.vblemma
pcmep.raw_verb_lemma = pcmep.vblemma #.V_lemmaPDE


# combine corpora, retaining only the columns we need
cols = [:corpus, :text_id, :sentence_id, :mean_date, :construction, :raw_verb_lemma, :verb_lemma, :form_AG, :form_REC, :tokentype, :tokentype_AG, :tokentype_REC]
data = vcat(ppcme[!, cols], plaeme[!, cols], pcmep[!, cols])
pceec = pceec[!, cols]


# writeout, pceec separately (if at all)
CSV.write("$outdir/data-prepared.csv", data)
#CSV.write("$outdir/pceec-prepared.csv", pceec)



