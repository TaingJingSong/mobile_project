import React, { useState } from "react";
import { LoadingOutlined, PlusOutlined } from "@ant-design/icons";
import { Flex, message, Upload } from "antd";
import type { GetProp, UploadProps } from "antd";

type FileType = Parameters<GetProp<UploadProps, "beforeUpload">>[0];

interface UploadProfileProps {
  value?: string;
  onChange?: (url: string) => void;
  action?: string;
}

const getBase64 = (img: FileType): Promise<string> =>
  new Promise((resolve) => {
    const reader = new FileReader();
    reader.addEventListener("load", () => resolve(reader.result as string));
    reader.readAsDataURL(img);
  });

const beforeUpload = (file: FileType) => {
  const isJpgOrPng =
    file.type === "image/jpeg" || file.type === "image/png";

  if (!isJpgOrPng) {
    message.error("You can only upload JPG/PNG file!");
  }

  const isLt2M = file.size / 1024 / 1024 < 2;

  if (!isLt2M) {
    message.error("Image must be smaller than 2MB!");
  }

  return isJpgOrPng && isLt2M;
};

const UploadProfile: React.FC<UploadProfileProps> = ({
  value,
  onChange,
  action = "",
}) => {
  const [loading, setLoading] = useState(false);

  const handleChange: UploadProps["onChange"] = async (info) => {
    if (info.file.status === "uploading") {
      setLoading(true);
      return;
    }

    if (info.file.status === "done" || info.file.originFileObj) {
      const base64 = await getBase64(info.file.originFileObj as FileType);
      setLoading(false);

      onChange?.(base64);
    }
  };

  const uploadButton = (
    <button style={{ border: 0, background: "none" }} type="button">
      {loading ? <LoadingOutlined /> : <PlusOutlined />}
      <div style={{ marginTop: 8 }}>Upload</div>
    </button>
  );

  return (
    <Flex>
      <Upload
        name="avatar"
        listType="picture-circle"
        showUploadList={false}
        action={action}
        beforeUpload={beforeUpload}
        onChange={handleChange}
      >
        {value ? (
          <img
            draggable={false}
            src={value}
            alt="avatar"
            style={{ width: "100%" }}
          />
        ) : (
          uploadButton
        )}
      </Upload>
    </Flex>
  );
};

export default UploadProfile;