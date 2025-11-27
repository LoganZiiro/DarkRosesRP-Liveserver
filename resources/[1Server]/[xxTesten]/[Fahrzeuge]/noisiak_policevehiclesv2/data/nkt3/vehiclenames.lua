local data = {
    -- Model name
    ["nkt3"] = "Police Transporter",
    -- Callsigns Left
    ["NKT3_CSIGN_L0"] = "Num. O",
    ["NKT3_CSIGN_L1"] = "Num. 1",
    ["NKT3_CSIGN_L2"] = "Num. 2",
    ["NKT3_CSIGN_L3"] = "Num. 3",
    ["NKT3_CSIGN_L4"] = "Num. 4",
    ["NKT3_CSIGN_L5"] = "Num. 5",
    ["NKT3_CSIGN_L6"] = "Num. 6",
    ["NKT3_CSIGN_L7"] = "Num. 7",
    ["NKT3_CSIGN_L8"] = "Num. 8",
    ["NKT3_CSIGN_L9"] = "Num. 9",
    -- Callsigns Center
    ["NKT3_CSIGN_C0"] = "Num. 0",
    ["NKT3_CSIGN_C1"] = "Num. 1",
    ["NKT3_CSIGN_C2"] = "Num. 2",
    ["NKT3_CSIGN_C3"] = "Num. 3",
    ["NKT3_CSIGN_C4"] = "Num. 4",
    ["NKT3_CSIGN_C5"] = "Num. 5",
    ["NKT3_CSIGN_C6"] = "Num. 6",
    ["NKT3_CSIGN_C7"] = "Num. 7",
    ["NKT3_CSIGN_C8"] = "Num. 8",
    ["NKT3_CSIGN_C9"] = "Num. 9",
    -- Callsigns Right
    ["NKT3_CSIGN_R0"] = "Num. 0",
    ["NKT3_CSIGN_R1"] = "Num. 1",
    ["NKT3_CSIGN_R2"] = "Num. 2",
    ["NKT3_CSIGN_R3"] = "Num. 3",
    ["NKT3_CSIGN_R4"] = "Num. 4",
    ["NKT3_CSIGN_R5"] = "Num. 5",
    ["NKT3_CSIGN_R6"] = "Num. 6",
    ["NKT3_CSIGN_R7"] = "Num. 7",
    ["NKT3_CSIGN_R8"] = "Num. 8",
    ["NKT3_CSIGN_R9"] = "Num. 9",
    -- Callsigns Boot Left
    ["NKT3_CSIGN_RL0"] = "Num. 0",
    ["NKT3_CSIGN_RL1"] = "Num. 1",
    ["NKT3_CSIGN_RL2"] = "Num. 2",
    ["NKT3_CSIGN_RL3"] = "Num. 3",
    ["NKT3_CSIGN_RL4"] = "Num. 4",
    ["NKT3_CSIGN_RL5"] = "Num. 5",
    ["NKT3_CSIGN_RL6"] = "Num. 6",
    ["NKT3_CSIGN_RL7"] = "Num. 7",
    ["NKT3_CSIGN_RL8"] = "Num. 8",
    ["NKT3_CSIGN_RL9"] = "Num. 9",
    -- Callsigns Boot Right
    ["NKT3_CSIGN_RR0"] = "Num. 0",
    ["NKT3_CSIGN_RR1"] = "Num. 1",
    ["NKT3_CSIGN_RR2"] = "Num. 2",
    ["NKT3_CSIGN_RR3"] = "Num. 3",
    ["NKT3_CSIGN_RR4"] = "Num. 4",
    ["NKT3_CSIGN_RR5"] = "Num. 5",
    ["NKT3_CSIGN_RR6"] = "Num. 6",
    ["NKT3_CSIGN_RR7"] = "Num. 7",
    ["NKT3_CSIGN_RR8"] = "Num. 8",
    ["NKT3_CSIGN_RR9"] = "Num. 9",
    -- Callsigns Letters
    ["NKT3_CSIGN_A"] = "Char. A",
    ["NKT3_CSIGN_B"] = "Char. B",
    ["NKT3_CSIGN_C"] = "Char. C",
    ["NKT3_CSIGN_D"] = "Char. D",
    ["NKT3_CSIGN_E"] = "Char. E",
    ["NKT3_CSIGN_F"] = "Char. F",
    -- Police equipment
    ["NKT3_EQUIP"] = "Police Interior Equipment",
    -- Liveries
    ["NKT3_LIVLSPD"] = "LSPD Livery",
    ["NKT3_LIVBCSO"] = "BCSO Livery",
    ["NKT3_LIVDOC"] = "DOC Livery",
    ["NKT3_LIVLSPD_G"] = "Police (Ghost) Livery",
}

for entryHash, entryValue in pairs(data) do
    AddTextEntry(entryHash, entryValue)
end
