//
//  MetricsObserver.swift
//  MyAlbums
//

import MetricKit

/// Receives the system's daily reports about crashes and hangs. They stay on the device.
final class MetricsObserver: NSObject, MXMetricManagerSubscriber {
    func start() {
        MXMetricManager.shared.add(self)
    }

    func didReceive(_ payloads: [MXMetricPayload]) {
        Diagnostics.log("Metric reports received", count: payloads.count)
    }

    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        let crashes = payloads.compactMap(\.crashDiagnostics?.count).reduce(0, +)
        let hangs = payloads.compactMap(\.hangDiagnostics?.count).reduce(0, +)
        Diagnostics.log("Crashes reported by the system", count: crashes)
        Diagnostics.log("Hangs reported by the system", count: hangs)
    }
}
