$port = 8000
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Server running at http://localhost:$port"

while ($true) {
    $context = $listener.GetContext()
    $request = $context.Request
    $response = $context.Response
    
    $localPath = $request.Url.LocalPath
    if ($localPath -eq "/") { $localPath = "/index.html" }
    
    $filePath = "c:\Users\igorg\Documents\Code\Ketchup" + $localPath
    
    if (Test-Path $filePath -PathType Leaf) {
        $content = [System.IO.File]::ReadAllBytes($filePath)
        $response.ContentLength64 = $content.Length
        
        if ($filePath.EndsWith(".html")) {
            $response.ContentType = "text/html"
        } elseif ($filePath.EndsWith(".js")) {
            $response.ContentType = "application/javascript"
        } elseif ($filePath.EndsWith(".css")) {
            $response.ContentType = "text/css"
        }
        
        $response.OutputStream.Write($content, 0, $content.Length)
    } else {
        $response.StatusCode = 404
        $response.ContentType = "text/plain"
        $responseBytes = [Text.Encoding]::UTF8.GetBytes("404 Not Found")
        $response.OutputStream.Write($responseBytes, 0, $responseBytes.Length)
    }
    
    $response.OutputStream.Close()
}
