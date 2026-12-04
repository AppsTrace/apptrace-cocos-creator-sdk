import { _decorator, Camera, Canvas, Color, Component, Graphics, Label, Layers, Node, sys, UITransform } from 'cc';
import Apptrace from './Apptrace';

const { ccclass } = _decorator;

@ccclass('ApptraceExample')
export class ApptraceExample extends Component {
    private result!: Label;
    private get canTestNative(): boolean {
        return sys.isNative && (sys.os === sys.OS.ANDROID || sys.os === sys.OS.IOS);
    }

    start(): void {
        const canvas = new Node('Canvas');
        canvas.layer = Layers.Enum.UI_2D;
        this.node.addChild(canvas);
        canvas.addComponent(UITransform).setContentSize(480, 320);

        const cameraNode = new Node('UI Camera');
        canvas.addChild(cameraNode);
        cameraNode.setPosition(0, 0, 1000);
        const camera = cameraNode.addComponent(Camera);
        camera.projection = Camera.ProjectionType.ORTHO;
        camera.orthoHeight = 160;
        camera.visibility = Layers.Enum.UI_2D;
        camera.clearFlags = Camera.ClearFlag.SOLID_COLOR;
        camera.clearColor = new Color(242, 246, 250);
        canvas.addComponent(Canvas).cameraComponent = camera;

        this.addLabel(canvas, 'Apptrace Cocos Creator', 98, 25, new Color(28, 48, 70));

        const button = new Node('Get install parameters');
        button.layer = Layers.Enum.UI_2D;
        canvas.addChild(button);
        button.setPosition(0, 42);
        button.addComponent(UITransform).setContentSize(270, 42);
        const background = button.addComponent(Graphics);
        background.fillColor = new Color(35, 101, 170);
        background.roundRect(-135, -21, 270, 42, 8);
        background.fill();
        this.addLabel(button, 'Get install parameters', 0, 18, Color.WHITE);
        button.on(Node.EventType.TOUCH_END, this.getInstall, this);

        this.result = this.addLabel(canvas, '', -38, 17, new Color(46, 64, 81));
        this.result.overflow = Label.Overflow.RESIZE_HEIGHT;
        this.result.node.getComponent(UITransform)!.setContentSize(420, 96);
        if (this.canTestNative) {
            this.result.string = 'Waiting for install data or a wake-up link.';
            Apptrace.registerWakeUp((data) => this.showResult('Wake-up', data));
        } else {
            this.result.string = 'Preview mode. Build for Android or iOS to test native callbacks.';
        }
    }

    private getInstall(): void {
        if (!this.canTestNative) {
            this.result.string = 'Preview mode. Build for Android or iOS to test install parameters.';
            return;
        }
        this.result.string = 'Requesting install parameters…';
        Apptrace.getInstall((data) => this.showResult('Install', data));
    }

    private showResult(source: string, data: string): void {
        if (this.isValid) {
            this.result.string = source + '\n' + data;
        }
    }

    private addLabel(parent: Node, text: string, y: number, size: number, color: Color): Label {
        const node = new Node(text || 'Result');
        node.layer = Layers.Enum.UI_2D;
        parent.addChild(node);
        node.setPosition(0, y);
        const label = node.addComponent(Label);
        label.fontSize = size;
        label.lineHeight = size + 5;
        label.color = color;
        label.string = text;
        return label;
    }
}
