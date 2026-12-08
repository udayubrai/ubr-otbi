-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 380.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
<div id="content1" onmousemove="fun(event)">
    <a href="">Print</a> - <a href="">Export</a>
</div>
<style>
    .ResultLinksCell {
        position: fixed;
        top: -20px;
        left: 0px
    }
</style>
<script>
    function fun() {
        var i;
        var element = document.getElementsByTagName("a");
        for (i = 0; i < element.length; i++) {
            if (element[i].target == 'obipsAnsPrnWnd' || element[i].name == 'html')
                element[i].parentNode.removeChild(element[i]);
        }
        var i = 0;
        if (document.getElementById("content1")) {
            for (var l = 0; l < element.length; l++) {
                if (element[l].title == "Print in different format") {
                    document.getElementById("content1").innerHTML = "<a href=\"javascript:void()\" onclick=\"" + element[l].getAttribute("onclick") + "\" >Print</a>";
                    var content = document.getElementById("content1").innerHTML;
                }
                if (element[l].title == "Export to different format") {
                    document.getElementById("content1").innerHTML = content + " - " + "<a href=\"javascript:void()\" onclick=\"" + element[l].getAttribute("onclick") + "\" >Export</a>";
                    i++
                    if (i == 1) break;
                }
            }
        }
    }
</script>