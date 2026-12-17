/*
 * Embark Widgets - mWidgets.js
 * (c) 2013, Greg Willits
 *
 *--------------------------------------------------------------------------------------------------------------------
 * Licensing:   http://creativecommons.org/licenses/by/3.0/
 * Attribution: In your source code, please include something similar to:
 *              "Elements of the UI may be from Embark Widgets (c) 2013, Greg Willits"
 *--------------------------------------------------------------------------------------------------------------------
*/

$(document).ready(function()
{
	//------------------------------------------------------------------------------------------------------------------
	//	General Widget Cleanup
	//------------------------------------------------------------------------------------------------------------------

	// ::ToDo:: [gw] 2013-09-08
	// could probably use a global var to make a list of which cleanup functions are needed
	// based on which functions added the decorators in the first place
	$('html').on('click', function(event)
	{
 		var menuTitles = $(document).find('.mMENUBarTitle');
		$(menuTitles).removeClass('mMENUActive');

 		var menuTitles = $(document).find('.mMENUPillTitle');
		$(menuTitles).removeClass('mMENUActive');

 		var menuTitles = $(document).find('.mMENUTabTitle');
		$(menuTitles).removeClass('mMENUActive');

 		var buttons = $(document).find('.mMENUBtn,.mMENUBtnLeftCap,.mMENUBtnRightCap');
		$(buttons).removeClass('mBTNSelected');

 		var subMenus = $(document).find('.mMENUSubOwner');
		$(subMenus).removeClass('mMENUSubSelected');

		// Have to specifically clear any submenus first
		// to fix a rendering artifact bug in Safari.
 		var allMenus = $(document).find('.mMENUSub');
		$(allMenus).hide();

 		var allMenus = $(document).find('.mMENU');
		$(allMenus).hide();
	});



	//------------------------------------------------------------------------------------------------------------------
	//	Button-specific State Handling
	//------------------------------------------------------------------------------------------------------------------

 	$('button,a.mBTNQuiet').on('mouseenter', function(event)
 	{
 		$(this).addClass('mBTNHover');
	});


 	$('button,a.mBTNQuiet').on('mouseleave', function(event)
 	{
 		$(this).removeClass('mBTNHover');
	});


 	$('button.mBTNAlt,a.mBTNAlt').on('mouseenter', function(event)
 	{
 		$(this).removeClass('mBTNAlt');
 		$(this).addClass('mBTNAltHover');
	});


 	$('button.mBTNAlt,a.mBTNAlt').on('mouseleave', function(event)
 	{
 		$(this).removeClass('mBTNAltHover');
 		$(this).addClass('mBTNAlt');
	});


 	$('button.mBTNInverse,a.mBTNInverse').on('mouseenter', function(event)
 	{
 		$(this).removeClass('mBTNInverse');
 		$(this).addClass('mBTNInverseHover');
	});


 	$('button.mBTNInverse,a.mBTNInverse').on('mouseleave', function(event)
 	{
 		$(this).removeClass('mBTNInverseHover');
 		$(this).addClass('mBTNInverse');
	});


 	$('.mMENUBtn,.mMENUBtnLeftCap,.mMENUBtnRightCap').on('click', function(event)
 	{
		if ($(this).hasClass('mBTNSelected')) {
	 		$(this).removeClass('mBTNSelected');
		} else {
			$(this).addClass('mBTNSelected');
		}

		event.stopPropagation();
	});


	$('.mBTNLeftSeg,.mBTNMiddleSeg,.mBTNRightSeg').on('click', function(event)
	{
		var segments = $(this).closest('.mBTNSegmentedButtons').find('button');
		if ($(segments).length != 0) {
			$(segments).removeClass('mBTNSelectedSegment');
			$(this).addClass('mBTNSelectedSegment');
		}

		event.stopPropagation();
	});



	//------------------------------------------------------------------------------------------------------------------
	//	Menu and DropMenu State Handling
	//------------------------------------------------------------------------------------------------------------------

	$('.mMENUBarTitle,.mMENUPillTitle,.mMENUTabTitle,.mMENUBtn,.mMENUBtnRightCap,.mMENUBtnLeftCap').on('click', function(event)
	{
		var thisMenu = $(this).parent().closest('.mMENURoot').children('ul').first();

		if ($(thisMenu).is(':visible')) {
			$(thisMenu).hide();
			if ($(this).hasClass('mMENUBarTitle')) {
				$(this).removeClass('mMENUActive');
			}
			if ($(this).hasClass('mMENUPillTitle')) {
				$(this).removeClass('mMENUActive');
			}
			if ($(this).hasClass('mMENUTabTitle')) {
				$(this).removeClass('mMENUActive');
			}

		} else {
	 		var allMenuTitles = $(document).find('.mMENUBarTitle');
			$(allMenuTitles).removeClass('mMENUActive');

	 		var allMenuTitles = $(document).find('.mMENUPillTitle');
			$(allMenuTitles).removeClass('mMENUActive');

	 		var allMenuTitles = $(document).find('.mMENUTabTitle');
			$(allMenuTitles).removeClass('mMENUActive');

			var allMenus = $(document).find('.mMENU');
			$(allMenus).not($(thisMenu));
			$(allMenus).hide();

			$(thisMenu).show();
			if ($(this).hasClass('mMENUBarTitle')) {
				$(this).addClass('mMENUActive');
			}
			if ($(this).hasClass('mMENUTabTitle')) {
				$(this).addClass('mMENUActive');
			}
		}

		event.stopPropagation();
	});


	$('.mMENUSegmented').on('click', function(event)
	{
		var viewTitles = $(this).closest('.mMENUList').find('a');
		$(viewTitles).removeClass('mMENUSelected');
		$(this).addClass('mMENUSelected');

		event.stopPropagation();
	});


	$('.mMENUTabTitle').on('click', function(event)
	{
		var viewTitles = $(this).closest('.mMENUList').find('a');
		$(viewTitles).removeClass('mMENUTabSelected');
		$(this).addClass('mMENUTabSelected');

		event.stopPropagation();
	});


 	$('.mMENUTabTitle').on('mouseenter', function(event)
 	{
 		$(this).addClass('mMENUTabHover');
	});


 	$('.mMENUTabTitle').on('mouseleave', function(event)
 	{
 		$(this).removeClass('mMENUTabHover');
	});


	//------------------------------------------------------------------------------------------------------------------
	//	SubMenu State Handling
	//------------------------------------------------------------------------------------------------------------------

	$('.mMENUSubOwner').on('mouseenter',
		function ()
		{
			var thisMenu = $(this).parent().closest('.mMENURoot').children('ul').first();
			$(thisMenu).show();
		}
	).on('mouseleave',
		function ()
		{
			$(this).removeClass('mMENUSubSelected');
			var thisMenu = $(this).parent().closest('.mMENURoot').children('ul').first();
			$(thisMenu).hide();
		}
	);


 	$('.mMENUSub').on('mouseenter', function(event)
 	{
		var thisMenu = $(this).parent().closest('.mMENURoot').children('ul').first();
		$(thisMenu).show();

		var menuOwner = $(this).parent().closest('.mMENURoot').children('a').first();
		$(menuOwner).addClass('mMENUSubSelected');
	});


 	$('.mMENUSub').on('mouseleave', function(event)
 	{
		var thisMenu = $(this).parent().closest('.mMENURoot').children('ul').first();
		$(thisMenu).hide();

		var menuOwner = $(this).parent().closest('.mMENURoot').children('a').first();
		$(menuOwner).removeClass('mMENUSubSelected');
	});



	//------------------------------------------------------------------------------------------------------------------
	//	Pagination
	//------------------------------------------------------------------------------------------------------------------

	$('html').on('click', function(event)
	{
    var allMenus = $(document).find('.mPAGEDropMenu');
    $(allMenus).hide();

 		var buttons = $(document).find('.mPAGEDropMenuBtn');
		$(buttons).removeClass('mPAGEDropMenuSelected');

  	    event.stopPropagation();
	});


 	$('.mPAGEDropMenuBtn').on('click', function(event)
 	{
		if ($(this).hasClass('mPAGEDropMenuSelected')) {
	 		$(this).removeClass('mPAGEDropMenuSelected');
		} else {
			$(this).addClass('mPAGEDropMenuSelected');
		}

		event.stopPropagation();
	});


	$('.mPAGEDropMenuBtn').on('click', function(event)
	{
		if ($(this).hasClass('mPAGEDropMenuSelected')) {
	 		$(this).removeClass('mPAGEDropMenuSelected');
		} else {
			$(this).addClass('mPAGEDropMenuSelected');
		}

		var thisMenu = $(this).parent().closest('.mPAGEDropMenuRoot').children('ul').first();

		if ($(thisMenu).is(':visible')) {
			$(thisMenu).hide();

		} else {
			var allMenus = $(document).find('.mMENU');
			$(allMenus).not($(thisMenu));
			$(allMenus).hide();

			$(thisMenu).show();
		}

		event.stopPropagation();
	});


});


