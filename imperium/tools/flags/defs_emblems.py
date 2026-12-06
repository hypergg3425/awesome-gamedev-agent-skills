"""Hand-built conventional flags for polities whose banner is not securely attested (see docs/FLAGS.md)."""
from kit import F

F("seljuk_eagle", "heraldic_approx", "Great Seljuk eagle", [["f", "#1f4e8c"], ["border", "or", 0.05], ["ch", "eagle2", 0.5, 0.5, 0.66, "or", "#1f4e8c"]],
  "No single Seljuk flag is attested. The (double-headed) eagle is the most commonly depicted Seljuk dynastic emblem (Konya, Diyarbakir, Seljuk coinage and architecture); the blue field is conventional.", "low")
F("seljuk_rum", "heraldic_approx", "Seljuk of Rum lion and sun", [["f", "#8a2a2a"], ["border", "or", 0.05], ["ch", "sun16", 0.5, 0.42, 0.62, "or"], ["ch", "leopard", 0.5, 0.56, 0.3, "#8a2a2a", "or"]],
  "Lion-and-sun is attested on Rum Seljuk coins of Kaykhusraw II (1237-46); the red field is conventional.", "low")
F("almohad", "heraldic_approx", "Almohad white banner", [["f", "argent"], ["rect", "gules", 0.35, 0.2, 0.65, 0.8]], "Almohad banners were white; the red central square follows the Catalan Atlas-based reconstruction (low confidence).", "low")
F("almoravid", "heraldic_approx", "Almoravid banner", [["f", "sable"], ["border", "argent", 0.04], ["ch", "scimitar", 0.5, 0.5, 0.6, "argent"]], "The Almoravids (al-Mulaththamun, veiled in dark cloth) are conventionally given a dark banner; the sword emblem is conventional.", "low")
F("sarawak_brooke", "historical", "Raj of Sarawak (Brooke cross)", [["f", "sable"], ["region", 0.5, 0, 1, 0.5, [["f", "gules"]]], ["region", 0, 0.5, 0.5, 1, [["f", "gules"]]], ["+", "or", 0.2]], "Brooke Rajahs' flag: black and red quarters with a yellow cross (from 1870).", "high")
F("majapahit", "heraldic_approx", "Majapahit gula-kelapa", [["h", "gules", "argent"], ["ch", "sun16", 0.5, 0.5, 0.5, "#e0b030", "gules"]], "Red-and-white (gula kelapa) is attributed to Majapahit; the Surya Majapahit sun is its attested emblem on temples and coins.", "medium")
F("transylvania", "historical", "Transylvania arms", [["f", "azure"], ["fess", "gules", 0.5, 1.0], ["ch", "eagle", 0.3, 0.27, 0.34, "sable", "or"], ["ch", "sun16", 0.18, 0.77, 0.26, "or"], ["ch", "crescent", 0.82, 0.77, 0.26, "argent"]], "Arms of the Principality of Transylvania: turul eagle, sun and moon, castles (castles omitted).", "medium")
F("hainaut_arms", "heraldic_approx", "Hainaut", [["f", "or"], ["ch", "lion", 0.5, 0.5, 0.7, "sable", "or"]], "Gold with a black lion, as for Flanders; Hainaut's own arms are quartered (simplified).", "low")
F("kongo_cross", "heraldic_approx", "Kingdom of Kongo", [["f", "argent"], ["border", "azure", 0.05], ["ch", "cross_pattee", 0.5, 0.5, 0.62, "azure"]], "Kongo's Christian kings used the cross; the exact banner is not securely attested.", "low")
