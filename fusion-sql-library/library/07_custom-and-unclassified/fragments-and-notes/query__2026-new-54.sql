-- ============================================================
-- REPORT  : Query (fragments-and-notes)
-- MODULE  : 07_custom-and-unclassified / fragments-and-notes
-- TABLES  : 
-- PARAMS  : 
-- VERSION : Oracle Fusion (legacy library, validate in your pod)
-- STATUS  : LEGACY
-- SOURCE  : 2026/new 54.sql (last saved 2026-11-13)
-- FAMILY  : none (single query)
-- TAGS    : query
-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy
-- ============================================================
// Replace these with YOUR actual EmailJS credentials from steps above
window.EMAILJS_CONFIG = {
    publicKey: "fz_BwriHYAgn0NuSG",        // From Step 4
    serviceId: "service_ubr",        // From Step 2  
    templateId: "template_zv6lfyw"       // From Step 3
};

// Re-initialize EmailJS with your credentials
emailjs.init(window.EMAILJS_CONFIG.publicKey);

// Update the sync function
window.updateEmailConfig = function() {
    console.log("EmailJS configured with your credentials!");
    console.log("Service ID:", window.EMAILJS_CONFIG.serviceId);
    console.log("Template ID:", window.EMAILJS_CONFIG.templateId);
    alert("EmailJS is now configured! Try the 'Sync to Gmail' button.");
};

// Run the update
window.updateEmailConfig();
