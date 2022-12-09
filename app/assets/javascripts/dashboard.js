// This is a manifest file that'll be compiled into application.js, which will include all the files
// listed below.
//
// Any JavaScript/Coffee file within this directory, lib/assets/javascripts, or any plugin's
// vendor/assets/javascripts directory can be referenced here using a relative path.
//
// It's not advisable to add code directly here, but if you do, it'll appear at the bottom of the
// compiled file. JavaScript code in this file should be added after the last require_* statement.
//
// Read Sprockets README (https://github.com/rails/sprockets#sprockets-directives) for details
// about supported directives.
//
//= require rails-ujs
//= require activestorage
//  require turbolinks
//= require admin/node_modules/jquery/dist/jquery.min.js
//= require admin/node_modules/popper.js/dist/umd/popper.min.js
//= require admin/node_modules/bootstrap/dist/js/bootstrap.min.js
//= require admin/node_modules/perfect-scrollbar/dist/js/perfect-scrollbar.jquery.min.js
//= require admin/node_modules/datatables.net/js/jquery.dataTables.js
//= require admin/node_modules/datatables.net-bs4/js/dataTables.bootstrap4.js
//  require admin/node_modules/jquery-bar-rating/dist/jquery.barrating.min.js
//  require admin/node_modules/chart.js/dist/Chart.min.js
//  require admin/node_modules/raphael/raphael.min.js
//  require admin/node_modules/morris.js/morris.min.js
//  require admin/node_modules/jquery-sparkline/jquery.sparkline.min.js
//= require admin/js/off-canvas.js
//= require admin/js/hoverable-collapse.js
//= require admin/js/toastr.js
//= require admin/js/misc.js
//  require admin/js/settings.js
//  require admin/js/todolist.js
//  require admin/js/dashboard.js
//  require admin/js/data-table.js
//  require admin/node_modules/datatables.net/js/jquery.dataTables.js
//  require admin/node_modules/datatables.net-bs4/js/dataTables.bootstrap4.js
//= require local-time

$(document).ready(function () {
    var window_width = $(window).width();
    if (window.location.pathname === '/dashboard/games' && window.location.search === "") {
        if (window_width < 576) {
            $('.row-offcanvas').addClass('active')
        }
    }
});
