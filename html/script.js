window.addEventListener('message', (event) => {
    var data = event.data;
    if(data.type == "showUI")
    {
        document.querySelector('body').style.opacity = '1';
        document.querySelector('body').style.visibility = 'visible';

        $(".servername").text(data.servername);
        $(".secondheading").text(data.secondheading);
        $(".heading").text(data.deactivatedtext);
        $(".smalltext").html(data.smalltext);
    }
    else 
    {
        document.querySelector('body').style.opacity = '0';
        document.querySelector('body').style.visibility = 'hidden';
    }
});



