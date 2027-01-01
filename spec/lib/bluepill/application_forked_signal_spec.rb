# frozen_string_literal: true

require "tmpdir"

# A process that the daemon forks has the daemon's signal traps until it
# execs its command
describe Bluepill::Application do
  let(:base_dir) { Dir.mktmpdir }
  let(:app) { described_class.new("test", base_dir:) }

  before do
    logger = instance_double(Bluepill::Logger)
    allow(logger).to receive(:prefix_with).and_return(logger)
    allow(Bluepill::Logger).to receive(:new).and_return(logger)
    FileUtils.mkdir_p(File.dirname(app.pid_file))
    File.write(app.pid_file, "1")
  end

  after { FileUtils.remove_entry(base_dir) }

  describe "setup_signal_traps" do
    let(:traps) { {} }
    let(:events) { [] }

    before do
      allow(Signal).to receive(:trap) { |signal, &block| traps[signal] = block }
      app.send(:setup_signal_traps)
      forked_pid = Process.pid + 1
      allow(Process).to receive(:pid).and_return(forked_pid)
      allow(Process).to receive(:kill) { |signal, pid| events << [:kill, signal, pid - forked_pid] }
      allow(Signal).to receive(:trap) { |*args| events << [:trap, *args] }
    end

    it "lets TERM end a forked process" do
      traps["TERM"].call(15)
      expect(events).to eq([[:trap, 15, "SYSTEM_DEFAULT"], [:kill, 15, 0]])
    end

    it "keeps the daemon's pid file when a forked process gets TERM" do
      traps["TERM"].call(15)
      expect(File).to exist(app.pid_file)
    end
  end

  # These use real signals, so they run in processes of their own
  describe "a forked process that's signaled before it execs", if: RUBY_ENGINE == "ruby" do
    # Run a block in a forked process, which never runs the specs' exit hooks
    def fork_process
      fork do
        yield
      ensure
        Process.exit!
      end
    end

    # Fork a daemon that traps signals, forks a process and signals it, and
    # return the signal that ended the process. Otherwise it ends by itself.
    def signal_that_ended_process(signal)
      reader, writer = IO.pipe
      daemon = fork_process do
        app.send(:setup_signal_traps)
        child = fork_process { sleep(1) }
        Process.kill(signal, child)
        writer.write(Process.wait2(child).last.termsig)
      end
      writer.close
      Process.wait(daemon)
      reader.read.to_i
    end

    %w[TERM INT].each do |signal|
      it "ends on #{signal}" do
        expect(signal_that_ended_process(signal)).to eq(Signal.list.fetch(signal))
      end

      it "keeps the daemon's pid file on #{signal}" do
        signal_that_ended_process(signal)
        expect(File).to exist(app.pid_file)
      end
    end
  end
end
