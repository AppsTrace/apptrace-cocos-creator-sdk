import { log, native, sys } from "cc";

export type AppInfoCallback = (appInfo: string) => void;

export default class Apptrace {
    private static _hasAddNativeEventListener = false;
    private static _getInstallCallback: AppInfoCallback | null = null;
    private static _registerWakeUpCallback: AppInfoCallback | null = null;

    private static _addNativeEventListener() {
        if (sys.isNative && (sys.os === sys.OS.IOS || sys.os === sys.OS.ANDROID)) {
            native.jsbBridgeWrapper.addNativeEventListener("installEvent", (appInfo: string) => {
                log("installEvent appInfo: " + appInfo);

                if (Apptrace._getInstallCallback) {
                    Apptrace._getInstallCallback(appInfo);
                }
            });

            native.jsbBridgeWrapper.addNativeEventListener("wakeUpEvent", (appInfo: string) => {
                log("wakeupEvent appInfo: " + appInfo);

                if (Apptrace._registerWakeUpCallback) {
                    Apptrace._registerWakeUpCallback(appInfo);
                }
            });
        }
    }

    private static _dispatchEventToNative(methodName: string, arg?: string) {
        if (!this._hasAddNativeEventListener) {
            this._addNativeEventListener();

            this._hasAddNativeEventListener = true;
        }

        if (sys.isNative && (sys.os === sys.OS.IOS || sys.os === sys.OS.ANDROID)) {
            native.jsbBridgeWrapper.dispatchEventToNative(methodName, arg);
        } else {
            log("this platform is not currently supported");
        }
    }

    public static getInstall(callback: AppInfoCallback) {
        if (null == callback) {
            return;
        }

        this._getInstallCallback = callback;
        this._dispatchEventToNative("getInstall");
    }

    public static registerWakeUp(callback: AppInfoCallback) {
        if (null == callback) {
            return;
        }

        this._registerWakeUpCallback = callback;
        this._dispatchEventToNative("registerWakeUp");
    }
}

