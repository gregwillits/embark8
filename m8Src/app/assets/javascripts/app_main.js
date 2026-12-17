
//------------------------------------------------------------------------------------------------------------------
//!	Generic View Toggles
//------------------------------------------------------------------------------------------------------------------

function mJS_viewHelp(topic) {
	aWindow=window.open(topic,"", "toolbar=no,status=no,width=400,height=500,scrollbars=yes,resizable=yes");
}


function mJS_toggleDisplayBlock(idOf) {
	var element = document.getElementById(idOf);
	if (element != undefined) {
		if (element.style.display == 'none') {
			element.style.display = 'block';
		}else{
			element.style.display = 'none';
		}
	}
}



