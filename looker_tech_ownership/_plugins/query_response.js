looker.plugins.visualizations.add({
    create: function (element, config) {
        element.innerHTML = "<div style='padding: 16px;'><pre id='data_content'></pre></div>";
    },
    updateAsync: function (data, element, config, queryResponse, details, done) {
        // Convert the query response to a JSON string with formatting
        var dataContent = JSON.stringify(queryResponse.data[0], null, 2);

        // Display the JSON content in a pre element
        document.getElementById("data_content").innerText = dataContent;

        done();
    }
});
