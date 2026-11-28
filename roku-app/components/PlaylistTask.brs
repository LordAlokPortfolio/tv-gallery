sub init()
    m.top.functionName = "doWork"
end sub

sub doWork()
    cfg = ParseJson(ReadAsciiFile("pkg:/config.json"))
    url = ""
    if cfg <> invalid and cfg.playlist_url <> invalid then url = cfg.playlist_url

    list = invalid
    if url <> "" then
        list = parsePlaylist(httpGet(url))
    end if
    if list = invalid or list.Count() = 0 then
        list = parsePlaylist(ReadAsciiFile("pkg:/playlist.json"))
    end if
    if list = invalid then list = []

    m.top.items = interleave(list)
    m.top.runs = m.top.runs + 1
end sub

function parsePlaylist(text as string) as dynamic
    if text = "" then return invalid
    parsed = ParseJson(text)
    if parsed = invalid or parsed.items = invalid then return invalid
    out = []
    for each it in parsed.items
        if it.image <> invalid and it.image <> "" then
            artist = ""
            title = ""
            qr = ""
            site = ""
            if it.artist <> invalid then artist = it.artist
            if it.title <> invalid then title = it.title
            if it.qr <> invalid then qr = it.qr
            if it.site <> invalid then site = it.site
            out.Push({ artist: artist, title: title, image: it.image, qr: qr, site: site })
        end if
    end for
    return out
end function

' Equal time per artist: group by artist, then take one image from each group in turn.
function interleave(list as object) as object
    groups = {}
    order = []
    for each it in list
        k = it.artist
        if k = "" then k = "~filler"
        if not groups.DoesExist(k) then
            groups[k] = []
            order.Push(k)
        end if
        groups[k].Push(it)
    end for

    shuffle(order)
    for each k in order
        shuffle(groups[k])
    end for

    result = []
    added = true
    round = 0
    while added
        added = false
        for each k in order
            g = groups[k]
            if round < g.Count() then
                result.Push(g[round])
                added = true
            end if
        end for
        round = round + 1
    end while
    return result
end function

sub shuffle(arr as object)
    for i = arr.Count() - 1 to 1 step -1
        j = Rnd(i + 1) - 1
        tmp = arr[i]
        arr[i] = arr[j]
        arr[j] = tmp
    end for
end sub

function httpGet(url as string) as string
    req = CreateObject("roUrlTransfer")
    req.SetCertificatesFile("common:/certs/ca-bundle.crt")
    req.InitClientCertificates()
    req.EnableEncodings(true)
    req.SetUrl(url)
    return req.GetToString()
end function
