fn main() {
    let root = "../../../.repos/rustdesk/libs";
    let (a, b) = (format!("{root}/base/protos"), format!("{root}/hbb_common/protos"));
    protobuf_codegen::Codegen::new()
        .pure()
        .includes([&a, &b])
        .input(format!("{a}/message.proto"))
        .input(format!("{b}/rendezvous.proto"))
        .cargo_out_dir("protos")
        .run_from_script();
}
