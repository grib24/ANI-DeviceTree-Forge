#include <aidl/android/hardware/gatekeeper/BnGatekeeper.h>
#include <aidl/android/hardware/gatekeeper/GatekeeperEnrollResponse.h>
#include <aidl/android/hardware/gatekeeper/GatekeeperVerifyResponse.h>
#include <android/binder_manager.h>
#include <android/binder_process.h>
#include <android/hardware/gatekeeper/1.0/IGatekeeper.h>
#include <log/log.h>
#include <unistd.h>

using aidl::android::hardware::gatekeeper::BnGatekeeper;
using aidl::android::hardware::gatekeeper::GatekeeperEnrollResponse;
using aidl::android::hardware::gatekeeper::GatekeeperVerifyResponse;
using android::sp;
using android::hardware::hidl_vec;
using HidlGatekeeper = android::hardware::gatekeeper::V1_0::IGatekeeper;
using HidlResponseCode = android::hardware::gatekeeper::V1_0::GatekeeperResponseCode;

class GatekeeperAidlBridge : public BnGatekeeper {
  public:
    explicit GatekeeperAidlBridge(sp<HidlGatekeeper> hidl) : hidl_(std::move(hidl)) {}

    ndk::ScopedAStatus enroll(int32_t uid,
                              const std::vector<uint8_t>& currentPasswordHandle,
                              const std::vector<uint8_t>& currentPassword,
                              const std::vector<uint8_t>& desiredPassword,
                              GatekeeperEnrollResponse* _aidl_return) override {
        if (!hidl_) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        hidl_vec<uint8_t> curHandle(currentPasswordHandle);
        hidl_vec<uint8_t> curPwd(currentPassword);
        hidl_vec<uint8_t> newPwd(desiredPassword);

        ndk::ScopedAStatus status = ndk::ScopedAStatus::ok();
        auto ret = hidl_->enroll(
            static_cast<uint32_t>(uid), curHandle, curPwd, newPwd,
            [&](const android::hardware::gatekeeper::V1_0::GatekeeperResponse& rsp) {
                if (rsp.code == HidlResponseCode::STATUS_OK) {
                    _aidl_return->statusCode = STATUS_OK;
                    _aidl_return->timeoutMs = 0;
                    _aidl_return->data.assign(rsp.data.begin(), rsp.data.end());
                } else if (rsp.code == HidlResponseCode::STATUS_REENROLL) {
                    _aidl_return->statusCode = STATUS_REENROLL;
                    _aidl_return->timeoutMs = 0;
                    _aidl_return->data.assign(rsp.data.begin(), rsp.data.end());
                } else if (rsp.code == HidlResponseCode::ERROR_RETRY_TIMEOUT) {
                    _aidl_return->statusCode = ERROR_RETRY_TIMEOUT;
                    _aidl_return->timeoutMs = static_cast<int32_t>(rsp.timeout);
                } else {
                    status = ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
                }
            });
        if (!ret.isOk()) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        return status;
    }

    ndk::ScopedAStatus verify(int32_t uid,
                              int64_t challenge,
                              const std::vector<uint8_t>& enrolledPasswordHandle,
                              const std::vector<uint8_t>& providedPassword,
                              GatekeeperVerifyResponse* _aidl_return) override {
        if (!hidl_) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        hidl_vec<uint8_t> handle(enrolledPasswordHandle);
        hidl_vec<uint8_t> pwd(providedPassword);

        ndk::ScopedAStatus status = ndk::ScopedAStatus::ok();
        auto ret = hidl_->verify(
            static_cast<uint32_t>(uid), static_cast<uint64_t>(challenge), handle, pwd,
            [&](const android::hardware::gatekeeper::V1_0::GatekeeperResponse& rsp) {
                if (rsp.code == HidlResponseCode::STATUS_OK) {
                    _aidl_return->statusCode = STATUS_OK;
                    _aidl_return->timeoutMs = 0;
                    _aidl_return->hardwareAuthToken.assign(rsp.data.begin(), rsp.data.end());
                } else if (rsp.code == HidlResponseCode::STATUS_REENROLL) {
                    _aidl_return->statusCode = STATUS_REENROLL;
                    _aidl_return->timeoutMs = 0;
                    _aidl_return->hardwareAuthToken.assign(rsp.data.begin(), rsp.data.end());
                } else if (rsp.code == HidlResponseCode::ERROR_RETRY_TIMEOUT) {
                    _aidl_return->statusCode = ERROR_RETRY_TIMEOUT;
                    _aidl_return->timeoutMs = static_cast<int32_t>(rsp.timeout);
                } else {
                    status = ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
                }
            });
        if (!ret.isOk()) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        return status;
    }

    ndk::ScopedAStatus deleteUser(int32_t uid) override {
        if (!hidl_) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        ndk::ScopedAStatus status = ndk::ScopedAStatus::ok();
        auto ret = hidl_->deleteUser(
            static_cast<uint32_t>(uid),
            [&](const android::hardware::gatekeeper::V1_0::GatekeeperResponse& rsp) {
                if (rsp.code != HidlResponseCode::STATUS_OK) {
                    status = ndk::ScopedAStatus::fromServiceSpecificError(ERROR_NOT_IMPLEMENTED);
                }
            });
        if (!ret.isOk()) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        return status;
    }

    ndk::ScopedAStatus deleteAllUsers() override {
        if (!hidl_) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        ndk::ScopedAStatus status = ndk::ScopedAStatus::ok();
        auto ret = hidl_->deleteAllUsers(
            [&](const android::hardware::gatekeeper::V1_0::GatekeeperResponse& rsp) {
                if (rsp.code != HidlResponseCode::STATUS_OK) {
                    status = ndk::ScopedAStatus::fromServiceSpecificError(ERROR_NOT_IMPLEMENTED);
                }
            });
        if (!ret.isOk()) {
            return ndk::ScopedAStatus::fromServiceSpecificError(ERROR_GENERAL_FAILURE);
        }
        return status;
    }

  private:
    sp<HidlGatekeeper> hidl_;
};

int main() {
    ABinderProcess_setThreadPoolMaxThreadCount(1);
    ABinderProcess_startThreadPool();

    sp<HidlGatekeeper> hidl = nullptr;
    for (int i = 0; i < 30; ++i) {
        hidl = HidlGatekeeper::getService("default", false);
        if (hidl != nullptr) break;
        usleep(500000);
    }
    if (hidl == nullptr) {
        ALOGE("aera-gatekeeper-bridge: failed to get HIDL gatekeeper@1.0 service");
        return 1;
    }

    std::shared_ptr<GatekeeperAidlBridge> bridge =
        ndk::SharedRefBase::make<GatekeeperAidlBridge>(hidl);
    const std::string instance = std::string(GatekeeperAidlBridge::descriptor) + "/default";
    binder_status_t st = AServiceManager_addService(bridge->asBinder().get(), instance.c_str());
    if (st != STATUS_OK) {
        ALOGE("aera-gatekeeper-bridge: AServiceManager_addService failed (%d)", st);
        return 1;
    }

    ALOGI("aera-gatekeeper-bridge: registered %s -> HIDL 1.0", instance.c_str());
    ABinderProcess_joinThreadPool();
    return 0;
}
