package cli

import std.convert.Parsable

public interface ConvertFromString<T> {
    static func convert(value: String): T
    static func tryConvert(value: String): ?T
}

extend String <: ConvertFromString<String> {
    public static func convert(value: String) {
        value
    }

    public static func tryConvert(value: String) {
        Some(value)
    }
}

extend UInt8 <: ConvertFromString<UInt8> {
    public static func convert(value: String) {
        value |> UInt8.parse
    }

    public static func tryConvert(value: String) {
        value |> UInt8.tryParse
    }
}

extend UInt16 <: ConvertFromString<UInt16> {
    public static func convert(value: String) {
        value |> UInt16.parse
    }

    public static func tryConvert(value: String) {
        value |> UInt16.tryParse
    }
}

extend UInt32 <: ConvertFromString<UInt32> {
    public static func convert(value: String) {
        value |> UInt32.parse
    }

    public static func tryConvert(value: String) {
        value |> UInt32.tryParse
    }
}

extend UInt64 <: ConvertFromString<UInt64> {
    public static func convert(value: String) {
        value |> UInt64.parse
    }

    public static func tryConvert(value: String) {
        value |> UInt64.tryParse
    }
}

extend Int8 <: ConvertFromString<Int8> {
    public static func convert(value: String) {
        value |> Int8.parse
    }

    public static func tryConvert(value: String) {
        value |> Int8.tryParse
    }
}

extend Int16 <: ConvertFromString<Int16> {
    public static func convert(value: String) {
        value |> Int16.parse
    }

    public static func tryConvert(value: String) {
        value |> Int16.tryParse
    }
}

extend Int32 <: ConvertFromString<Int32> {
    public static func convert(value: String) {
        value |> Int32.parse
    }

    public static func tryConvert(value: String) {
        value |> Int32.tryParse
    }
}

extend Int64 <: ConvertFromString<Int64> {
    public static func convert(value: String) {
        value |> Int64.parse
    }

    public static func tryConvert(value: String) {
        value |> Int64.tryParse
    }
}

extend Float16 <: ConvertFromString<Float16> {
    public static func convert(value: String) {
        value |> Float16.parse
    }

    public static func tryConvert(value: String) {
        value |> Float16.tryParse
    }
}

extend Float32 <: ConvertFromString<Float32> {
    public static func convert(value: String) {
        value |> Float32.parse
    }

    public static func tryConvert(value: String) {
        value |> Float32.tryParse
    }
}

extend Float64 <: ConvertFromString<Float64> {
    public static func convert(value: String) {
        value |> Float64.parse
    }

    public static func tryConvert(value: String) {
        value |> Float64.tryParse
    }
}

extend Rune <: ConvertFromString<Rune> {
    public static func convert(value: String) {
        value |> Rune.parse
    }

    public static func tryConvert(value: String) {
        value |> Rune.tryParse
    }
}

extend Bool <: ConvertFromString<Bool> {
    public static func convert(value: String) {
        value |> Bool.parse
    }

    public static func tryConvert(value: String) {
        value |> Bool.tryParse
    }
}
