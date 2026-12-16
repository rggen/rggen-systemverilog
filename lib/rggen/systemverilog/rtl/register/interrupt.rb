# frozen_string_literal: true

RgGen.define_simple_feature(:register, :interrupt) do
  sv_rtl do
    include RgGen::SystemVerilog::RTL::RegisterIndex

    build do
      @irq_ports = register.interrupts&.to_h do |irq|
        port_name = :"#{irq.name}_interrupt"
        output port_name, {
          name: "o_#{register.full_name('_')}_#{irq.name}", width: 1,
          array_size: register.array_size(hierarchical: true)
        }
        [irq.name, entity_identifiers[port_name]]
      end
    end

    main_code :register do |code|
      register.interrupts &&
        (code << process_template)
    end

    private

    def width
      register.width
    end

    def source_bits(irq)
      hex(irq.source_bits, width)
    end

    def irq_port(irq)
      @irq_ports[irq.name]
    end
  end
end
