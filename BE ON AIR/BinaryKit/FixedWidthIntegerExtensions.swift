//
//  FixedWidthIntegerExtensions.swift
//  
//
//  Created by Devran on 01.10.19.
//

extension FixedWidthInteger {
    var bytes: [UInt8] {
        return (0..<(bitWidth / UInt8.bitWidth)).map {
            UInt8(truncatingIfNeeded: self >> ($0 * UInt8.bitWidth))
        }.reversed()
    }
    
    var bites: [UInt8] {
        var _endian = littleEndian
        let bytePtr = withUnsafePointer(to: &_endian) {
            $0.withMemoryRebound(to: UInt8.self, capacity: MemoryLayout<Self>.size) {
                UnsafeBufferPointer(start: $0, count: MemoryLayout<Self>.size)
            }
        }
        return [UInt8](bytePtr)
    }
    
}
