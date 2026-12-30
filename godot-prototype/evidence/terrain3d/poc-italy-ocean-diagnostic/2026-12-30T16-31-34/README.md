Failed diagnostic fixture: the original world's asynchronous _ready had not
finished and poc_sicily was still null when the fixture accessed it. Owned test
processes stopped. Exact helper/log retained; no rendering qualification claimed.
Corrected fixture must await the plugin's native_ready state.
