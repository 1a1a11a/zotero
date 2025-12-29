# this script retrieves incomplete entries from zotero and find the bib with full information

################# scripts to run in Zotero javascript ##################
# titles = []
# var items = Zotero.getActiveZoteroPane().getSelectedItems();

# for (const item of items) {
#     const title = item.getField("title");
#     titles.push(title);
# }
# titles

set -eu
################# scripts to get bib ###################
while IFS= read -r line; do
	Q=${line// /+};
	echo "$line"
	result=$(curl -s "https://dblp.org/search/publ/api?q=${Q}&format=json" | jq)
	status=$(echo ${result} | jq .result.status.text);
	if [[ ${status} != *"OK"* ]]; then
		echo "result not OK ${status}"
		continue
	fi

	# echo ${result} | jq
	echo ${result} | jq '.result.hits."@total"'

	n=$(echo ${result} | jq '.result.hits."@total"');
	if [[ "${n}" == "" ]]; then
		echo "empty result $(echo ${result} | jq '.result.hits.')"
		continue
	else
		n=$(echo $n | tr -d '"')
	fi

	if [[ "${n}" == 0 ]]; then
		continue;
	fi

	url=$(echo ${result}|jq ".result.hits.hit[].info.url")
	if [[ ${url} == '"http'* ]]; then
		url2=$(echo $url | tr -d '"')
		echo ${url2}.bib
		wget -q ${url2}.bib
	else
		echo "url is not correct ${url}"
	fi
	sleep 8;
	echo
done < input_data
