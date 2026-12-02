//! ICEAOS Remote: fixed settings for our own build.
//!
//! The app name, server address and server public key are written into
//! `libs/hbb_common` at build time by `iceaos/brand.sh`. This module only
//! pins the runtime options every ICEAOS Remote install must share.

use base::config::keys;
use hbb_common::config;

/// Called from `load_custom_client()`, which every entry point runs early
/// (GUI, service, CLI).
pub fn apply() {
    let mut overwrite = config::OVERWRITE_SETTINGS.write().unwrap();
    // Never offer the upstream RustDesk release as an "update".
    overwrite.insert(keys::OPTION_ENABLE_CHECK_UPDATE.to_owned(), "N".to_owned());
    overwrite.insert(keys::OPTION_ALLOW_AUTO_UPDATE.to_owned(), "N".to_owned());
    // Unattended access: only the permanent password set during install
    // lets a session in, nobody has to click "accept" on the register.
    overwrite.insert(
        keys::OPTION_VERIFICATION_METHOD.to_owned(),
        "use-permanent-password".to_owned(),
    );
    overwrite.insert(keys::OPTION_APPROVE_MODE.to_owned(), "password".to_owned());
    drop(overwrite);
    // ICEAOS look: dark theme unless the user picks another one.
    config::DEFAULT_LOCAL_SETTINGS
        .write()
        .unwrap()
        .insert("theme".to_owned(), "dark".to_owned());
    // No "Powered by" line under the main window.
    config::BUILTIN_SETTINGS
        .write()
        .unwrap()
        .insert(keys::OPTION_HIDE_POWERED_BY_ME.to_owned(), "Y".to_owned());
}
