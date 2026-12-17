
//------------------------------------------------------------------------------------------------------------------
//!	App jQuery
//
//	Site behaviours that use jQuery or jQuery UI. Plain JavaScript goes in app_plain.js.
//	Each init function checks that its elements are on the page, so this file is safe to load everywhere.
//------------------------------------------------------------------------------------------------------------------

$(document).ready(function()
{
	mJQ_initValueListOptionSorting();
});



//------------------------------------------------------------------------------------------------------------------
//!	Value List Options: drag to reorder
//
//	Rows live in #mVLSTOptionRows, one <form data-option-id="..."> per option, dragged by .mVLSTDragHandle.
//	On drop, the moved option's id and its new row index (0-based) go into the hidden #mVLSTMoveOption form,
//	which posts sasActionMoveOption to AdminValuelistsController. The page then redraws in the new order.
//------------------------------------------------------------------------------------------------------------------

function mJQ_initValueListOptionSorting() {

	var optionRows = $('#mVLSTOptionRows');

	if (optionRows.length == 0) {
		return;		// not on this page
	}

	if (!$.fn.sortable) {
		return;		// jQuery UI is not loaded on this page
	}

	optionRows.sortable({
		items:                '> form',
		handle:               '.mVLSTDragHandle',
		axis:                 'y',
		placeholder:          'mVLSTOptionPlaceholder',
		forcePlaceholderSize: true,
		update:               mJQ_submitValueListOptionMove
	});

	return;
}



function mJQ_submitValueListOptionMove(event, ui) {

	var moveForm = $('#mVLSTMoveOption');
	var optionId = ui.item.data('option-id');
	var newIndex = ui.item.index();

	moveForm.find('input[name="sas_form[option_id]"]').val(optionId);
	moveForm.find('input[name="sas_form[new_index]"]').val(newIndex);
	moveForm.get(0).submit();

	return;
}
