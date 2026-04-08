function fn() {}

// Genera timestamp para hoy a la hora indicada
function getTimestamp(hour) {
    var now = new Date();
    var y   = now.getUTCFullYear();
    var m   = String(now.getUTCMonth() + 1).padStart(2, '0');
    var d   = String(now.getUTCDate()).padStart(2, '0');
    var h   = String(hour).padStart(2, '0');
    return y + '-' + m + '-' + d + 'T' + h + ':00:00Z';
}