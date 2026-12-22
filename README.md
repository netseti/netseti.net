# NetSeti — запасной адрес новостей

Здесь лежит копия подписанных новостей NetSeti: `feed.json` и подпись `feed.json.sig`. Каждые полчаса копия
обновляется с netseti.com (`copy-news.sh`). Подпись проверяется открытым ключом `news-key.pem`, более старый выпуск
не заменяет новый. Приложение и программа NetSeti проверяют подпись и сами, поэтому этому адресу доверять не нужно.

A copy of the signed NetSeti news (`feed.json` and its signature `feed.json.sig`), renewed from netseti.com every half
hour. The signature is checked with the public key `news-key.pem`; an older issue never replaces a newer one. The NetSeti
app and program check the signature themselves, so this address needs no trust.
