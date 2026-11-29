sub init()
    m.pa = m.top.findNode("pa")
    m.pb = m.top.findNode("pb")
    m.bar = m.top.findNode("bar")
    m.credit = m.top.findNode("credit")
    m.qr = m.top.findNode("qr")
    m.qrBg = m.top.findNode("qrBg")
    m.zoomA = m.top.findNode("zoomA")
    m.zoomB = m.top.findNode("zoomB")
    m.fadeInB = m.top.findNode("fadeInB")
    m.fadeOutB = m.top.findNode("fadeOutB")
    m.holdTimer = m.top.findNode("holdTimer")
    m.waitTimer = m.top.findNode("waitTimer")
    m.fadeDoneTimer = m.top.findNode("fadeDoneTimer")
    m.hideTimer = m.top.findNode("hideTimer")
    m.refreshTimer = m.top.findNode("refreshTimer")
    m.playlistTask = m.top.findNode("playlistTask")

    applyConfig()

    m.items = []
    m.idx = 0
    m.bVisible = false
    m.pending = invalid
    m.started = false

    m.holdTimer.observeField("fire", "onHold")
    m.waitTimer.observeField("fire", "onWait")
    m.fadeDoneTimer.observeField("fire", "onFadeDone")
    m.hideTimer.observeField("fire", "onHide")
    m.refreshTimer.observeField("fire", "onRefresh")
    m.playlistTask.observeField("runs", "onPlaylist")

    m.launchTimer = m.top.findNode("launchTimer")
    m.launchTimer.observeField("fire", "signalLaunch")
    m.launchSignaled = false
    m.launchTimer.control = "start"

    m.refreshTimer.control = "start"
    m.playlistTask.control = "RUN"
end sub

' Tells Roku the first screen is showing (certification launch-time check).
' Fires when the first image is ready, or after 8 seconds at the latest.
sub signalLaunch()
    if m.launchSignaled then return
    m.launchSignaled = true
    m.top.signalBeacon("AppLaunchComplete")
end sub

sub applyConfig()
    cfg = ParseJson(ReadAsciiFile("pkg:/config.json"))
    hold = 30
    qrSecs = 20
    refreshHours = 6
    if cfg <> invalid then
        if cfg.hold_seconds <> invalid then hold = cfg.hold_seconds
        if cfg.qr_seconds <> invalid then qrSecs = cfg.qr_seconds
        if cfg.refresh_hours <> invalid then refreshHours = cfg.refresh_hours
    end if
    if hold < 8 then hold = 8
    m.holdTimer.duration = hold
    m.hideTimer.duration = qrSecs
    m.refreshTimer.duration = refreshHours * 3600
    m.top.findNode("zoomA").duration = hold + 4
    m.top.findNode("zoomB").duration = hold + 4
end sub

sub onPlaylist()
    r = m.playlistTask.items
    if r = invalid or r.Count() = 0 then return
    m.items = r
    if m.started then
        if m.idx >= m.items.Count() then m.idx = 0
        return
    end if
    m.idx = 0
    first = nextItem()
    m.pending = first
    m.pa.uri = first.image
    m.waitTimer.control = "start"
end sub

function nextItem() as object
    if m.items.Count() = 0 then return invalid
    if m.idx >= m.items.Count() then m.idx = 0
    p = m.items[m.idx]
    m.idx = m.idx + 1
    return p
end function

function hiddenPoster() as object
    if m.bVisible then return m.pa
    return m.pb
end function

sub loadHidden()
    p = nextItem()
    if p = invalid then return
    hidden = hiddenPoster()
    hidden.scale = [1.0, 1.0]
    hidden.uri = p.image
    m.pending = p
end sub

sub onWait()
    if not m.started then
        st = m.pa.loadStatus
        if st = "ready" then
            m.started = true
            signalLaunch()
            m.zoomA.control = "start"
            showItem(m.pending)
            loadHidden()
            m.holdTimer.control = "start"
        else if st = "failed" then
            first = nextItem()
            m.pending = first
            m.pa.uri = first.image
            m.waitTimer.control = "start"
        else
            m.waitTimer.control = "start"
        end if
    else
        tryTransition()
    end if
end sub

sub onHold()
    tryTransition()
end sub

sub tryTransition()
    hidden = hiddenPoster()
    st = hidden.loadStatus
    if st = "ready" then
        if m.bVisible then
            m.fadeOutB.control = "start"
            m.zoomA.control = "start"
        else
            m.fadeInB.control = "start"
            m.zoomB.control = "start"
        end if
        m.bVisible = not m.bVisible
        showItem(m.pending)
        m.fadeDoneTimer.control = "start"
    else if st = "failed" then
        loadHidden()
        m.waitTimer.control = "start"
    else
        m.waitTimer.control = "start"
    end if
end sub

sub onFadeDone()
    loadHidden()
    m.holdTimer.control = "start"
end sub

sub showItem(p as object)
    text = "TV Gallery"
    if p.artist <> "" then
        text = "Art by " + p.artist
        if p.title <> "" then text = text + "   |   " + p.title
        if p.site <> "" then text = text + "   |   " + p.site
    else if p.title <> "" then
        text = p.title
    end if
    m.credit.text = text
    m.bar.visible = true
    m.credit.visible = true

    if p.qr <> "" then
        m.qr.uri = p.qr
        m.qr.visible = true
        m.qrBg.visible = true
    else
        m.qr.visible = false
        m.qrBg.visible = false
    end if
    m.hideTimer.control = "stop"
    m.hideTimer.control = "start"
end sub

sub onHide()
    m.bar.visible = false
    m.credit.visible = false
    m.qr.visible = false
    m.qrBg.visible = false
end sub

sub onRefresh()
    m.playlistTask.control = "RUN"
end sub
