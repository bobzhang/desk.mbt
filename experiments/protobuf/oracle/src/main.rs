//! Prints one line per message type and field: `Type.field <tab> hex <tab> json`.
//! Every field, so every `oneof` variant, is set to a value that is not its default.
use protobuf::reflect::{
    FieldDescriptor, FileDescriptor, MessageDescriptor, ReflectValueBox, RuntimeFieldType,
    RuntimeType,
};
use protobuf::MessageDyn;

include!(concat!(env!("OUT_DIR"), "/protos/mod.rs"));

fn sample(t: &RuntimeType, depth: u32) -> ReflectValueBox {
    match t {
        RuntimeType::I32 => ReflectValueBox::I32(-77),
        RuntimeType::I64 => ReflectValueBox::I64(-7_000_000_000),
        RuntimeType::U32 => ReflectValueBox::U32(4_000_000_000),
        RuntimeType::U64 => ReflectValueBox::U64(u64::MAX - 5),
        RuntimeType::F32 => ReflectValueBox::F32(1.5),
        RuntimeType::F64 => ReflectValueBox::F64(-2.25),
        RuntimeType::Bool => ReflectValueBox::Bool(true),
        RuntimeType::String => ReflectValueBox::String("héllo 桌面".into()),
        RuntimeType::VecU8 => ReflectValueBox::Bytes(vec![0, 255, 128, 1]),
        RuntimeType::Enum(e) => {
            let last = e.values().last().unwrap().value();
            ReflectValueBox::Enum(e.clone(), last)
        }
        RuntimeType::Message(m) => ReflectValueBox::Message(filled(m, depth + 1)),
    }
}

fn set(msg: &mut dyn MessageDyn, f: &FieldDescriptor, depth: u32) {
    match f.runtime_field_type() {
        RuntimeFieldType::Singular(t) => f.set_singular_field(msg, sample(&t, depth)),
        RuntimeFieldType::Repeated(t) => {
            let mut list = f.mut_repeated(msg);
            list.push(sample(&t, depth));
            list.push(sample(&t, depth));
        }
        RuntimeFieldType::Map(..) => panic!("no maps in these files"),
    }
}

/// A message with every plain field set, and the first variant of each `oneof`.
fn filled(m: &MessageDescriptor, depth: u32) -> Box<dyn MessageDyn> {
    let mut msg = m.new_instance();
    if depth < 5 {
        for f in m.fields() {
            let first = f
                .containing_oneof()
                .map_or(true, |o| o.fields().next().unwrap().name() == f.name());
            if first {
                set(&mut *msg, &f, depth);
            }
        }
    }
    msg
}

fn line(name: &str, msg: &dyn MessageDyn) {
    let hex: String = msg
        .write_to_bytes_dyn()
        .unwrap()
        .iter()
        .map(|b| format!("{b:02x}"))
        .collect();
    println!("{name}\t{hex}\t{}\t{}", protobuf_json_mapping::print_to_string(msg).unwrap(), protobuf_json_mapping::print_to_string_with_options(msg, &protobuf_json_mapping::PrintOptions { enum_values_int: true, ..Default::default() }).unwrap());
}

fn visit(m: &MessageDescriptor) {
    let name = m.full_name().trim_start_matches("hbb.").to_owned();
    line(&format!("{name}:empty"), &*m.new_instance());
    line(&format!("{name}:filled"), &*filled(m, 0));
    for f in m.fields() {
        let mut msg = m.new_instance();
        set(&mut *msg, &f, 0);
        line(&format!("{name}:{}", f.name()), &*msg);
    }
    for n in m.nested_messages() {
        visit(&n);
    }
}

fn file(d: &FileDescriptor) {
    for m in d.messages() {
        visit(&m);
    }
}

fn main() {
    file(message::file_descriptor());
    file(rendezvous::file_descriptor());
}
