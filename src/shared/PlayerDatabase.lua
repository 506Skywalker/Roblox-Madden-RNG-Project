local PlayerDatabase = {}

PlayerDatabase.Players = {
    -- COMMON (60-74)

    -- QB
    { Id = "p001", Name = "Mason Carter", Position = "QB", Rarity = "Common", Rating = 74 },
    { Id = "p002", Name = "Tyler Brooks", Position = "QB", Rarity = "Common", Rating = 68 },
    { Id = "p003", Name = "Cameron Hayes", Position = "QB", Rarity = "Common", Rating = 62 },

    -- RB
    { Id = "p004", Name = "Jaxon Reed", Position = "RB", Rarity = "Common", Rating = 73 },
    { Id = "p005", Name = "Marcus Hill", Position = "RB", Rarity = "Common", Rating = 67 },
    { Id = "p006", Name = "Dylan Price", Position = "RB", Rarity = "Common", Rating = 61 },

    -- WR
    { Id = "p007", Name = "Brandon Cole", Position = "WR", Rarity = "Common", Rating = 74 },
    { Id = "p008", Name = "Trey Morgan", Position = "WR", Rarity = "Common", Rating = 69 },
    { Id = "p009", Name = "Jordan Bell", Position = "WR", Rarity = "Common", Rating = 63 },

    -- TE
    { Id = "p010", Name = "Austin Miller", Position = "TE", Rarity = "Common", Rating = 72 },
    { Id = "p011", Name = "Logan Perry", Position = "TE", Rarity = "Common", Rating = 66 },
    { Id = "p012", Name = "Ethan Ward", Position = "TE", Rarity = "Common", Rating = 60 },

    -- DE
    { Id = "p013", Name = "Chase Foster", Position = "DE", Rarity = "Common", Rating = 74 },
    { Id = "p014", Name = "Blake Turner", Position = "DE", Rarity = "Common", Rating = 68 },
    { Id = "p015", Name = "Noah Griffin", Position = "DE", Rarity = "Common", Rating = 62 },

    -- DT
    { Id = "p016", Name = "Derek Stone", Position = "DT", Rarity = "Common", Rating = 73 },
    { Id = "p017", Name = "Caleb Mason", Position = "DT", Rarity = "Common", Rating = 67 },
    { Id = "p018", Name = "Wyatt Brooks", Position = "DT", Rarity = "Common", Rating = 61 },

    -- LB
    { Id = "p019", Name = "Hunter James", Position = "LB", Rarity = "Common", Rating = 74 },
    { Id = "p020", Name = "Cole Bennett", Position = "LB", Rarity = "Common", Rating = 68 },
    { Id = "p021", Name = "Ryan Cooper", Position = "LB", Rarity = "Common", Rating = 63 },

    -- CB
    { Id = "p022", Name = "Jayden Scott", Position = "CB", Rarity = "Common", Rating = 72 },
    { Id = "p023", Name = "Tyson Evans", Position = "CB", Rarity = "Common", Rating = 66 },
    { Id = "p024", Name = "Eli Parker", Position = "CB", Rarity = "Common", Rating = 60 },

    -- FS
    { Id = "p025", Name = "Carter Young", Position = "FS", Rarity = "Common", Rating = 73 },
    { Id = "p026", Name = "Myles Howard", Position = "FS", Rarity = "Common", Rating = 67 },
    { Id = "p027", Name = "Owen Brooks", Position = "FS", Rarity = "Common", Rating = 61 },

    -- SS
    { Id = "p028", Name = "Zayden King", Position = "SS", Rarity = "Common", Rating = 74 },
    { Id = "p029", Name = "Nolan Davis", Position = "SS", Rarity = "Common", Rating = 68 },
    { Id = "p030", Name = "Landon Gray", Position = "SS", Rarity = "Common", Rating = 62 },

    -- LT
    { Id = "p031", Name = "Gavin Wright", Position = "LT", Rarity = "Common", Rating = 72 },
    { Id = "p032", Name = "Connor Hayes", Position = "LT", Rarity = "Common", Rating = 66 },
    { Id = "p033", Name = "Evan Mitchell", Position = "LT", Rarity = "Common", Rating = 60 },

    -- LG
    { Id = "p034", Name = "Tristan Moore", Position = "LG", Rarity = "Common", Rating = 73 },
    { Id = "p035", Name = "Parker Lewis", Position = "LG", Rarity = "Common", Rating = 67 },
    { Id = "p036", Name = "Micah Reed", Position = "LG", Rarity = "Common", Rating = 61 },

    -- C
    { Id = "p037", Name = "Austin Hayes", Position = "C", Rarity = "Common", Rating = 74 },
    { Id = "p038", Name = "Brady Collins", Position = "C", Rarity = "Common", Rating = 68 },
    { Id = "p039", Name = "Jace Turner", Position = "C", Rarity = "Common", Rating = 62 },

    -- RG
    { Id = "p040", Name = "Mason Wright", Position = "RG", Rarity = "Common", Rating = 72 },
    { Id = "p041", Name = "Drew Bennett", Position = "RG", Rarity = "Common", Rating = 66 },
    { Id = "p042", Name = "Tyler Stone", Position = "RG", Rarity = "Common", Rating = 60 },

    -- RT
    { Id = "p043", Name = "Colton James", Position = "RT", Rarity = "Common", Rating = 74 },
    { Id = "p044", Name = "Ryder Cooper", Position = "RT", Rarity = "Common", Rating = 68 },
    { Id = "p045", Name = "Cody Foster", Position = "RT", Rarity = "Common", Rating = 62 },

    -- RARE (75-84)

    -- QB
    { Id = "p046", Name = "Dakota Rivers", Position = "QB", Rarity = "Rare", Rating = 84 },
    { Id = "p047", Name = "Jalen Cross", Position = "QB", Rarity = "Rare", Rating = 80 },
    { Id = "p048", Name = "Trevor Knight", Position = "QB", Rarity = "Rare", Rating = 75 },

    -- RB
    { Id = "p049", Name = "DeAndre Banks", Position = "RB", Rarity = "Rare", Rating = 83 },
    { Id = "p050", Name = "Malik Ford", Position = "RB", Rarity = "Rare", Rating = 79 },
    { Id = "p051", Name = "Kendrick Miles", Position = "RB", Rarity = "Rare", Rating = 76 },

    -- WR
    { Id = "p052", Name = "Jayce Williams", Position = "WR", Rarity = "Rare", Rating = 84 },
    { Id = "p053", Name = "Darius Mitchell", Position = "WR", Rarity = "Rare", Rating = 80 },
    { Id = "p054", Name = "Kobe Anderson", Position = "WR", Rarity = "Rare", Rating = 76 },

    -- TE
    { Id = "p055", Name = "Grayson Bell", Position = "TE", Rarity = "Rare", Rating = 82 },
    { Id = "p056", Name = "Jared Lawson", Position = "TE", Rarity = "Rare", Rating = 78 },
    { Id = "p057", Name = "Tanner Ellis", Position = "TE", Rarity = "Rare", Rating = 75 },

    -- DE
    { Id = "p058", Name = "Malachi Stone", Position = "DE", Rarity = "Rare", Rating = 84 },
    { Id = "p059", Name = "Braylon Hayes", Position = "DE", Rarity = "Rare", Rating = 80 },
    { Id = "p060", Name = "Damon Price", Position = "DE", Rarity = "Rare", Rating = 76 },

    -- DT
    { Id = "p061", Name = "Terrence Cole", Position = "DT", Rarity = "Rare", Rating = 83 },
    { Id = "p062", Name = "Javon Carter", Position = "DT", Rarity = "Rare", Rating = 79 },
    { Id = "p063", Name = "Khalil Brooks", Position = "DT", Rarity = "Rare", Rating = 75 },

    -- LB
    { Id = "p064", Name = "Denzel Ward", Position = "LB", Rarity = "Rare", Rating = 84 },
    { Id = "p065", Name = "Isaiah Grant", Position = "LB", Rarity = "Rare", Rating = 80 },
    { Id = "p066", Name = "Jeremiah Fox", Position = "LB", Rarity = "Rare", Rating = 76 },

    -- CB
    { Id = "p067", Name = "Camden Brooks", Position = "CB", Rarity = "Rare", Rating = 83 },
    { Id = "p068", Name = "Tavion Reed", Position = "CB", Rarity = "Rare", Rating = 79 },
    { Id = "p069", Name = "Marquis Hill", Position = "CB", Rarity = "Rare", Rating = 75 },

    -- FS
    { Id = "p070", Name = "Quincy James", Position = "FS", Rarity = "Rare", Rating = 82 },
    { Id = "p071", Name = "Dorian Scott", Position = "FS", Rarity = "Rare", Rating = 78 },
    { Id = "p072", Name = "Kylan Moore", Position = "FS", Rarity = "Rare", Rating = 75 },

    -- SS
    { Id = "p073", Name = "Javon King", Position = "SS", Rarity = "Rare", Rating = 84 },
    { Id = "p074", Name = "Rashad Evans", Position = "SS", Rarity = "Rare", Rating = 80 },
    { Id = "p075", Name = "Treyson Gray", Position = "SS", Rarity = "Rare", Rating = 76 },

    -- LT
    { Id = "p076", Name = "Dominic Wright", Position = "LT", Rarity = "Rare", Rating = 83 },
    { Id = "p077", Name = "Keaton Lewis", Position = "LT", Rarity = "Rare", Rating = 79 },
    { Id = "p078", Name = "Andre Collins", Position = "LT", Rarity = "Rare", Rating = 75 },

    -- LG
    { Id = "p079", Name = "Jalen Moore", Position = "LG", Rarity = "Rare", Rating = 82 },
    { Id = "p080", Name = "Brandon Hayes", Position = "LG", Rarity = "Rare", Rating = 78 },
    { Id = "p081", Name = "Cameron Reed", Position = "LG", Rarity = "Rare", Rating = 75 },

    -- C
    { Id = "p082", Name = "Trenton Davis", Position = "C", Rarity = "Rare", Rating = 84 },
    { Id = "p083", Name = "Marcus Bennett", Position = "C", Rarity = "Rare", Rating = 80 },
    { Id = "p084", Name = "Elliot Ward", Position = "C", Rarity = "Rare", Rating = 76 },

    -- RG
    { Id = "p085", Name = "Rylan Foster", Position = "RG", Rarity = "Rare", Rating = 83 },
    { Id = "p086", Name = "Jace Morgan", Position = "RG", Rarity = "Rare", Rating = 79 },
    { Id = "p087", Name = "Dylan Carter", Position = "RG", Rarity = "Rare", Rating = 75 },

    -- RT
    { Id = "p088", Name = "Kendall Stone", Position = "RT", Rarity = "Rare", Rating = 84 },
    { Id = "p089", Name = "Zachary Hill", Position = "RT", Rarity = "Rare", Rating = 80 },
    { Id = "p090", Name = "Tucker Price", Position = "RT", Rarity = "Rare", Rating = 76 },

    -- EPIC (85-89)

    -- QB
    { Id = "p091", Name = "Jace Holloway", Position = "QB", Rarity = "Epic", Rating = 89 },
    { Id = "p092", Name = "Kaden Rivers", Position = "QB", Rarity = "Epic", Rating = 87 },
    { Id = "p093", Name = "Malcolm Hayes", Position = "QB", Rarity = "Epic", Rating = 85 },

    -- RB
    { Id = "p094", Name = "Derrick Vaughn", Position = "RB", Rarity = "Epic", Rating = 89 },
    { Id = "p095", Name = "Tavon Brooks", Position = "RB", Rarity = "Epic", Rating = 87 },
    { Id = "p096", Name = "Kareem Foster", Position = "RB", Rarity = "Epic", Rating = 85 },

    -- WR
    { Id = "p097", Name = "Zayden Chase", Position = "WR", Rarity = "Epic", Rating = 89 },
    { Id = "p098", Name = "Marcellus King", Position = "WR", Rarity = "Epic", Rating = 87 },
    { Id = "p099", Name = "Tyrell Jackson", Position = "WR", Rarity = "Epic", Rating = 85 },

    -- TE
    { Id = "p100", Name = "Gunnar Steele", Position = "TE", Rarity = "Epic", Rating = 89 },
    { Id = "p101", Name = "Dawson Pierce", Position = "TE", Rarity = "Epic", Rating = 87 },
    { Id = "p102", Name = "Rhett Lawson", Position = "TE", Rarity = "Epic", Rating = 85 },

    -- DE
    { Id = "p103", Name = "Khalil Maddox", Position = "DE", Rarity = "Epic", Rating = 89 },
    { Id = "p104", Name = "Javion Cross", Position = "DE", Rarity = "Epic", Rating = 87 },
    { Id = "p105", Name = "Darius Knight", Position = "DE", Rarity = "Epic", Rating = 85 },

    -- DT
    { Id = "p106", Name = "Marcellus Grant", Position = "DT", Rarity = "Epic", Rating = 89 },
    { Id = "p107", Name = "Deon Wallace", Position = "DT", Rarity = "Epic", Rating = 87 },
    { Id = "p108", Name = "Tyson Maddox", Position = "DT", Rarity = "Epic", Rating = 85 },

    -- LB
    { Id = "p109", Name = "Isaiah Vaughn", Position = "LB", Rarity = "Epic", Rating = 89 },
    { Id = "p110", Name = "Denzel Carter", Position = "LB", Rarity = "Epic", Rating = 87 },
    { Id = "p111", Name = "Kendrick Stone", Position = "LB", Rarity = "Epic", Rating = 85 },

    -- CB
    { Id = "p112", Name = "Tavion Chase", Position = "CB", Rarity = "Epic", Rating = 89 },
    { Id = "p113", Name = "Jalen Maddox", Position = "CB", Rarity = "Epic", Rating = 87 },
    { Id = "p114", Name = "Camden Rivers", Position = "CB", Rarity = "Epic", Rating = 85 },

    -- FS
    { Id = "p115", Name = "Quincy Wallace", Position = "FS", Rarity = "Epic", Rating = 89 },
    { Id = "p116", Name = "Rashad Knight", Position = "FS", Rarity = "Epic", Rating = 87 },
    { Id = "p117", Name = "Dorian Vaughn", Position = "FS", Rarity = "Epic", Rating = 85 },

    -- SS
    { Id = "p118", Name = "Javion Steele", Position = "SS", Rarity = "Epic", Rating = 89 },
    { Id = "p119", Name = "Malachi Grant", Position = "SS", Rarity = "Epic", Rating = 87 },
    { Id = "p120", Name = "Treyson Cross", Position = "SS", Rarity = "Epic", Rating = 85 },

    -- LT
    { Id = "p121", Name = "Dominic Maddox", Position = "LT", Rarity = "Epic", Rating = 89 },
    { Id = "p122", Name = "Keaton Steele", Position = "LT", Rarity = "Epic", Rating = 87 },
    { Id = "p123", Name = "Andre Vaughn", Position = "LT", Rarity = "Epic", Rating = 85 },

    -- LG
    { Id = "p124", Name = "Jalen Rivers", Position = "LG", Rarity = "Epic", Rating = 89 },
    { Id = "p125", Name = "Brandon Knight", Position = "LG", Rarity = "Epic", Rating = 87 },
    { Id = "p126", Name = "Cameron Wallace", Position = "LG", Rarity = "Epic", Rating = 85 },

    -- C
    { Id = "p127", Name = "Trenton Chase", Position = "C", Rarity = "Epic", Rating = 89 },
    { Id = "p128", Name = "Marcus Steele", Position = "C", Rarity = "Epic", Rating = 87 },
    { Id = "p129", Name = "Elliot Maddox", Position = "C", Rarity = "Epic", Rating = 85 },

    -- RG
    { Id = "p130", Name = "Rylan Vaughn", Position = "RG", Rarity = "Epic", Rating = 89 },
    { Id = "p131", Name = "Jace Wallace", Position = "RG", Rarity = "Epic", Rating = 87 },
    { Id = "p132", Name = "Dylan Steele", Position = "RG", Rarity = "Epic", Rating = 85 },

    -- RT
    { Id = "p133", Name = "Kendall Rivers", Position = "RT", Rarity = "Epic", Rating = 89 },
    { Id = "p134", Name = "Zachary Maddox", Position = "RT", Rarity = "Epic", Rating = 87 },
    { Id = "p135", Name = "Tucker Knight", Position = "RT", Rarity = "Epic", Rating = 85 },

    -- LEGENDARY (90-94)

    -- QB
    { Id = "p136", Name = "Alexander Storm", Position = "QB", Rarity = "Legendary", Rating = 94 },
    { Id = "p137", Name = "Darius Legend", Position = "QB", Rarity = "Legendary", Rating = 92 },
    { Id = "p138", Name = "Khaleb Savage", Position = "QB", Rarity = "Legendary", Rating = 90 },

    -- RB
    { Id = "p139", Name = "Damian Thunder", Position = "RB", Rarity = "Legendary", Rating = 94 },
    { Id = "p140", Name = "Javon Blaze", Position = "RB", Rarity = "Legendary", Rating = 92 },
    { Id = "p141", Name = "Kareem Savage", Position = "RB", Rarity = "Legendary", Rating = 90 },

    -- WR
    { Id = "p142", Name = "Tyrese Lightning", Position = "WR", Rarity = "Legendary", Rating = 94 },
    { Id = "p143", Name = "Marquis Flash", Position = "WR", Rarity = "Legendary", Rating = 92 },
    { Id = "p144", Name = "Zayden Phoenix", Position = "WR", Rarity = "Legendary", Rating = 90 },

    -- TE
    { Id = "p145", Name = "Gunnar Titan", Position = "TE", Rarity = "Legendary", Rating = 94 },
    { Id = "p146", Name = "Dawson Iron", Position = "TE", Rarity = "Legendary", Rating = 92 },
    { Id = "p147", Name = "Rhett Hammer", Position = "TE", Rarity = "Legendary", Rating = 90 },

    -- DE
    { Id = "p148", Name = "Khalil Reaper", Position = "DE", Rarity = "Legendary", Rating = 94 },
    { Id = "p149", Name = "Javion Titan", Position = "DE", Rarity = "Legendary", Rating = 92 },
    { Id = "p150", Name = "Darius Havoc", Position = "DE", Rarity = "Legendary", Rating = 90 },

    -- DT
    { Id = "p151", Name = "Marcellus Beast", Position = "DT", Rarity = "Legendary", Rating = 94 },
    { Id = "p152", Name = "Deon Fortress", Position = "DT", Rarity = "Legendary", Rating = 92 },
    { Id = "p153", Name = "Tyson Mountain", Position = "DT", Rarity = "Legendary", Rating = 90 },

    -- LB
    { Id = "p154", Name = "Isaiah Predator", Position = "LB", Rarity = "Legendary", Rating = 94 },
    { Id = "p155", Name = "Denzel Warrior", Position = "LB", Rarity = "Legendary", Rating = 92 },
    { Id = "p156", Name = "Kendrick Viper", Position = "LB", Rarity = "Legendary", Rating = 90 },

    -- CB
    { Id = "p157", Name = "Tavion Lockdown", Position = "CB", Rarity = "Legendary", Rating = 94 },
    { Id = "p158", Name = "Jalen Shadow", Position = "CB", Rarity = "Legendary", Rating = 92 },
    { Id = "p159", Name = "Camden Ghost", Position = "CB", Rarity = "Legendary", Rating = 90 },

    -- FS
    { Id = "p160", Name = "Quincy Sentinel", Position = "FS", Rarity = "Legendary", Rating = 94 },
    { Id = "p161", Name = "Rashad Phantom", Position = "FS", Rarity = "Legendary", Rating = 92 },
    { Id = "p162", Name = "Dorian Eagle", Position = "FS", Rarity = "Legendary", Rating = 90 },

    -- SS
    { Id = "p163", Name = "Javion Enforcer", Position = "SS", Rarity = "Legendary", Rating = 94 },
    { Id = "p164", Name = "Malachi Thunder", Position = "SS", Rarity = "Legendary", Rating = 92 },
    { Id = "p165", Name = "Treyson Hammer", Position = "SS", Rarity = "Legendary", Rating = 90 },

    -- LT
    { Id = "p166", Name = "Dominic Fortress", Position = "LT", Rarity = "Legendary", Rating = 94 },
    { Id = "p167", Name = "Keaton Titan", Position = "LT", Rarity = "Legendary", Rating = 92 },
    { Id = "p168", Name = "Andre Ironwall", Position = "LT", Rarity = "Legendary", Rating = 90 },

    -- LG
    { Id = "p169", Name = "Jalen Bulldozer", Position = "LG", Rarity = "Legendary", Rating = 94 },
    { Id = "p170", Name = "Brandon Granite", Position = "LG", Rarity = "Legendary", Rating = 92 },
    { Id = "p171", Name = "Cameron Steel", Position = "LG", Rarity = "Legendary", Rating = 90 },

    -- C
    { Id = "p172", Name = "Trenton General", Position = "C", Rarity = "Legendary", Rating = 94 },
    { Id = "p173", Name = "Marcus Anchor", Position = "C", Rarity = "Legendary", Rating = 92 },
    { Id = "p174", Name = "Elliot Fortress", Position = "C", Rarity = "Legendary", Rating = 90 },

    -- RG
    { Id = "p175", Name = "Rylan Crusher", Position = "RG", Rarity = "Legendary", Rating = 94 },
    { Id = "p176", Name = "Jace Ironwall", Position = "RG", Rarity = "Legendary", Rating = 92 },
    { Id = "p177", Name = "Dylan Granite", Position = "RG", Rarity = "Legendary", Rating = 90 },

    -- RT
    { Id = "p178", Name = "Kendall Titan", Position = "RT", Rarity = "Legendary", Rating = 94 },
    { Id = "p179", Name = "Zachary Fortress", Position = "RT", Rarity = "Legendary", Rating = 92 },
    { Id = "p180", Name = "Tucker Steel", Position = "RT", Rarity = "Legendary", Rating = 90 },

    -- MYTHIC (95-99)

    -- QB
    { Id = "p181", Name = "Apollo King", Position = "QB", Rarity = "Mythic", Rating = 99 },
    { Id = "p182", Name = "Phoenix Prime", Position = "QB", Rarity = "Mythic", Rating = 97 },
    { Id = "p183", Name = "Maximus Gold", Position = "QB", Rarity = "Mythic", Rating = 95 },

    -- RB
    { Id = "p184", Name = "Ragnar Beast", Position = "RB", Rarity = "Mythic", Rating = 99 },
    { Id = "p185", Name = "Blaze Supreme", Position = "RB", Rarity = "Mythic", Rating = 97 },
    { Id = "p186", Name = "Titan Rush", Position = "RB", Rarity = "Mythic", Rating = 95 },

    -- WR
    { Id = "p187", Name = "Flash Godwin", Position = "WR", Rarity = "Mythic", Rating = 99 },
    { Id = "p188", Name = "Lightning Prime", Position = "WR", Rarity = "Mythic", Rating = 97 },
    { Id = "p189", Name = "Jetstream King", Position = "WR", Rarity = "Mythic", Rating = 95 },

    -- TE
    { Id = "p190", Name = "Atlas Colossus", Position = "TE", Rarity = "Mythic", Rating = 99 },
    { Id = "p191", Name = "Goliath Stone", Position = "TE", Rarity = "Mythic", Rating = 97 },
    { Id = "p192", Name = "Titan Prime", Position = "TE", Rarity = "Mythic", Rating = 95 },

    -- DE
    { Id = "p193", Name = "Doom Reaper", Position = "DE", Rarity = "Mythic", Rating = 99 },
    { Id = "p194", Name = "Inferno King", Position = "DE", Rarity = "Mythic", Rating = 97 },
    { Id = "p195", Name = "Oblivion", Position = "DE", Rarity = "Mythic", Rating = 95 },

    -- DT
    { Id = "p196", Name = "Mountain Crusher", Position = "DT", Rarity = "Mythic", Rating = 99 },
    { Id = "p197", Name = "Earthquake", Position = "DT", Rarity = "Mythic", Rating = 97 },
    { Id = "p198", Name = "Juggernaut", Position = "DT", Rarity = "Mythic", Rating = 95 },

    -- LB
    { Id = "p199", Name = "Valkyrie Prime", Position = "LB", Rarity = "Mythic", Rating = 99 },
    { Id = "p200", Name = "Warpath", Position = "LB", Rarity = "Mythic", Rating = 97 },
    { Id = "p201", Name = "Nemesis", Position = "LB", Rarity = "Mythic", Rating = 95 },

    -- CB
    { Id = "p202", Name = "Phantom Zero", Position = "CB", Rarity = "Mythic", Rating = 99 },
    { Id = "p203", Name = "Shadow King", Position = "CB", Rarity = "Mythic", Rating = 97 },
    { Id = "p204", Name = "Mirage", Position = "CB", Rarity = "Mythic", Rating = 95 },

    -- FS
    { Id = "p205", Name = "Sentinel Prime", Position = "FS", Rarity = "Mythic", Rating = 99 },
    { Id = "p206", Name = "Eagle Eye", Position = "FS", Rarity = "Mythic", Rating = 97 },
    { Id = "p207", Name = "Nightwatch", Position = "FS", Rarity = "Mythic", Rating = 95 },

    -- SS
    { Id = "p208", Name = "Thunder God", Position = "SS", Rarity = "Mythic", Rating = 99 },
    { Id = "p209", Name = "Warhammer", Position = "SS", Rarity = "Mythic", Rating = 97 },
    { Id = "p210", Name = "Warlord", Position = "SS", Rarity = "Mythic", Rating = 95 },

    -- LT
    { Id = "p211", Name = "Iron Fortress", Position = "LT", Rarity = "Mythic", Rating = 99 },
    { Id = "p212", Name = "Unbreakable", Position = "LT", Rarity = "Mythic", Rating = 97 },
    { Id = "p213", Name = "Titan Wall", Position = "LT", Rarity = "Mythic", Rating = 95 },

    -- LG
    { Id = "p214", Name = "Bulldozer Prime", Position = "LG", Rarity = "Mythic", Rating = 99 },
    { Id = "p215", Name = "Steel Titan", Position = "LG", Rarity = "Mythic", Rating = 97 },
    { Id = "p216", Name = "Granite King", Position = "LG", Rarity = "Mythic", Rating = 95 },

    -- C
    { Id = "p217", Name = "The General", Position = "C", Rarity = "Mythic", Rating = 99 },
    { Id = "p218", Name = "Iron Commander", Position = "C", Rarity = "Mythic", Rating = 97 },
    { Id = "p219", Name = "The Anchor", Position = "C", Rarity = "Mythic", Rating = 95 },

    -- RG
    { Id = "p220", Name = "Wrecking Ball", Position = "RG", Rarity = "Mythic", Rating = 99 },
    { Id = "p221", Name = "Stonewall", Position = "RG", Rarity = "Mythic", Rating = 97 },
    { Id = "p222", Name = "Iron Giant", Position = "RG", Rarity = "Mythic", Rating = 95 },

    -- RT
    { Id = "p223", Name = "Titan Shield", Position = "RT", Rarity = "Mythic", Rating = 99 },
    { Id = "p224", Name = "Fortress Prime", Position = "RT", Rarity = "Mythic", Rating = 97 },
    { Id = "p225", Name = "The Wall", Position = "RT", Rarity = "Mythic", Rating = 95 },
}

return PlayerDatabase