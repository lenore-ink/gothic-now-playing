// ============================================================
//  Gothic "Now Playing" Hovertext
//  A neon-purple, Fraktur-styled now-playing display for
//  Second Life / OpenSim. Purely visual: it simulates a
//  playlist with a progress bar, it does not stream audio.
//
//  Usage: drop into any prim. Control it by owner chat on
//  channel 9 (e.g. "/9 next") or by touching the prim.
//  License: MIT
// ============================================================

integer CH = 9;                      // chat command channel

// "Song title", duration in seconds
list PLAYLIST = [
    "𝔅𝔞𝔲𝔥𝔞𝔲𝔰 ✟ 𝔅𝔢𝔩𝔞 𝔏𝔲𝔤𝔬𝔰𝔦'𝔰 𝔇𝔢𝔞𝔡", 560,
    "𝔗𝔥𝔢 ℭ𝔲𝔯𝔢 ✟ 𝔏𝔲𝔩𝔩𝔞𝔟𝔶", 248,
    "𝔖𝔦𝔰𝔱𝔢𝔯𝔰 𝔬𝔣 𝔐𝔢𝔯𝔠𝔶 ✟ 𝔗𝔢𝔪𝔭𝔩𝔢 𝔬𝔣 𝔏𝔬𝔳𝔢", 240,
    "𝔖𝔦𝔬𝔲𝔵𝔰𝔦𝔢 ✟ 𝔖𝔭𝔢𝔩𝔩𝔟𝔬𝔲𝔫𝔡", 199,
    "𝔍𝔬𝔶 𝔇𝔦𝔳𝔦𝔰𝔦𝔬𝔫 ✟ 𝔏𝔬𝔳𝔢 𝔚𝔦𝔩𝔩 𝔗𝔢𝔞𝔯 𝔘𝔰 𝔄𝔭𝔞𝔯𝔱", 203,
    "𝔈𝔳𝔞𝔫𝔢𝔰𝔠𝔢𝔫𝔠𝔢 ✟ 𝔅𝔯𝔦𝔫𝔤 𝔐𝔢 𝔱𝔬 𝔏𝔦𝔣𝔢", 236,
    "𝔏𝔞𝔫𝔞 𝔇𝔢𝔩 ℜ𝔢𝔶 ✟ 𝔇𝔞𝔯𝔨 𝔓𝔞𝔯𝔞𝔡𝔦𝔰𝔢", 243,
    "𝔑𝔦𝔫𝔢 ℑ𝔫𝔠𝔥 𝔑𝔞𝔦𝔩𝔰 ✟ ℭ𝔩𝔬𝔰𝔢𝔯", 373,
    "𝔐𝔞𝔯𝔦𝔩𝔶𝔫 𝔐𝔞𝔫𝔰𝔬𝔫 ✟ 𝔅𝔢𝔞𝔲𝔱𝔦𝔣𝔲𝔩 𝔓𝔢𝔬𝔭𝔩𝔢", 218,
    "ℭ𝔥𝔢𝔩𝔰𝔢𝔞 𝔚𝔬𝔩𝔣𝔢 ✟ 𝔉𝔢𝔯𝔞𝔩 𝔏𝔬𝔳𝔢", 250
];

integer BAR_LEN = 10;
integer MAX_BYTES = 250;             // llSetText limit is 254 bytes

integer idx = 0;
integer elapsed = 0;
integer on = TRUE;
integer paused = FALSE;
integer shuffle = FALSE;
vector  col = <0.85, 0.6, 1.0>;      // light neon purple

integer count() { return llGetListLength(PLAYLIST) / 2; }

// Approximate UTF-8 byte length of a string
integer byteLen(string s)
{
    return llStringLength(llStringToBase64(s)) * 3 / 4;
}

string fmt(integer s)
{
    string r = (string)(s % 60);
    if (s % 60 < 10) r = "0" + r;
    return (string)(s / 60) + ":" + r;
}

show()
{
    if (!on) { llSetText("", ZERO_VECTOR, 0.0); return; }

    string name = llList2String(PLAYLIST, idx * 2);
    integer dur = llList2Integer(PLAYLIST, idx * 2 + 1);

    integer filled = (elapsed * BAR_LEN) / dur;
    string bar = "";
    integer i;
    for (i = 0; i < BAR_LEN; ++i)
    {
        if (i < filled) bar += "▰";
        else bar += "▱";
    }

    string icon = "⚰";
    if (paused) icon = "❚❚";

    string text = "✠ " + icon + " " + name + " " + icon + " ✠\n"
                + bar + " " + fmt(elapsed) + " / " + fmt(dur);

    // Fall back to a plain layout if the text would be cut off
    if (byteLen(text) > MAX_BYTES)
        text = name + "\n" + bar + " " + fmt(elapsed) + " / " + fmt(dur);

    llSetText(text, col, 1.0);
}

goTo(integer n)
{
    if (n < 0 || n >= count()) return;
    idx = n;
    elapsed = 0;
}

nextSong()
{
    integer old = idx;
    if (shuffle && count() > 1)
    {
        while (idx == old) idx = (integer)llFrand(count());
    }
    else idx = (idx + 1) % count();
    elapsed = 0;
}

prevSong()
{
    // Restart the song if more than 3s in, otherwise go back one
    if (elapsed > 3) elapsed = 0;
    else
    {
        idx = (idx - 1 + count()) % count();
        elapsed = 0;
    }
}

listSongs()
{
    integer i;
    for (i = 0; i < count(); ++i)
        llOwnerSay((string)(i + 1) + ". " + llList2String(PLAYLIST, i * 2)
            + " (" + fmt(llList2Integer(PLAYLIST, i * 2 + 1)) + ")");
}

menu()
{
    llDialog(llGetOwner(), "✠ Now Playing ✠",
        ["prev", "next", "pause", "play", "shuffle", "list", "on", "off"], CH);
}

default
{
    state_entry()
    {
        llListen(CH, "", llGetOwner(), "");
        llSetTimerEvent(1.0);
        show();
    }

    on_rez(integer p) { llResetScript(); }

    touch_start(integer n)
    {
        if (llDetectedKey(0) == llGetOwner()) menu();
    }

    listen(integer c, string n, key id, string m)
    {
        string low = llToLower(llStringTrim(m, STRING_TRIM));

        if (low == "off") on = FALSE;
        else if (low == "on") on = TRUE;
        else if (low == "pause") paused = TRUE;
        else if (low == "play") paused = FALSE;
        else if (low == "next") nextSong();
        else if (low == "prev") prevSong();
        else if (low == "list") listSongs();
        else if (low == "shuffle")
        {
            shuffle = !shuffle;
            if (shuffle) llOwnerSay("Shuffle: on");
            else llOwnerSay("Shuffle: off");
        }
        else if (llSubStringIndex(low, "goto ") == 0)
        {
            goTo((integer)llGetSubString(low, 5, -1) - 1);
        }
        else if (llSubStringIndex(low, "color ") == 0)
        {
            string name = llStringTrim(llGetSubString(low, 6, -1), STRING_TRIM);
            if (name == "purple")      col = <0.85, 0.6, 1.0>;
            else if (name == "red")    col = <1.0, 0.3, 0.35>;
            else if (name == "white")  col = <1.0, 1.0, 1.0>;
            else if (name == "blue")   col = <0.5, 0.7, 1.0>;
            else if (name == "green")  col = <0.4, 1.0, 0.6>;
            else if (name == "pink")   col = <1.0, 0.6, 0.85>;
        }
        show();
    }

    timer()
    {
        if (!paused && on)
        {
            ++elapsed;
            if (elapsed >= llList2Integer(PLAYLIST, idx * 2 + 1)) nextSong();
        }
        show();
    }
}
